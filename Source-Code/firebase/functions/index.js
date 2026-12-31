const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

/**
 * Computes verified Pre-Test vs. Post-Test improvement percentage from `results`.
 */
exports.calculateAssessmentImprovement = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const uid = request.auth.uid;

  const preSnap = await db.collection("results").doc(`${uid}_pre_test`).get();
  const postSnap = await db.collection("results").doc(`${uid}_post_test`).get();

  const prePct = preSnap.exists ? preSnap.data().percentage || 0 : null;
  const postPct = postSnap.exists ? postSnap.data().percentage || 0 : null;
  const improvement =
    prePct !== null && postPct !== null ? Math.round(postPct - prePct) : null;

  return {
    uid,
    preTestPercentage: prePct,
    postTestPercentage: postPct,
    improvementPoints: improvement,
  };
});

/**
 * Automatically updates user aggregate quiz metrics whenever a `results` doc is written.
 */
exports.onResultWritten = onDocumentWritten("results/{resultId}", async (event) => {
  const after = event.data?.after?.data();
  if (!after || !after.userId) return;

  const uid = after.userId;
  const resultsSnap = await db
    .collection("results")
    .where("userId", "==", uid)
    .get();

  let sumPct = 0;
  let count = 0;
  resultsSnap.forEach((doc) => {
    const pct = doc.data().percentage;
    if (typeof pct === "number") {
      sumPct += pct;
      count += 1;
    }
  });

  const avg = count > 0 ? Math.round(sumPct / count) : 0;
  await db.collection("users").doc(uid).set(
    {
      averageQuizScore: avg,
      totalAssessmentsTaken: count,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );
});

/**
 * Returns server-side smart recommendations based on Firestore `learning_progress` & `results`.
 */
exports.getSmartRecommendations = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const uid = request.auth.uid;

  const progressSnap = await db.collection("learning_progress").doc(uid).get();
  const completed = progressSnap.exists
    ? progressSnap.data().completedLessonIds || []
    : [];

  const allLessonsSnap = await db.collection("lessons").get();
  const incompleteLessons = allLessonsSnap.docs
    .map((d) => d.data())
    .filter((l) => !completed.includes(l.id))
    .slice(0, 5);

  return {
    uid,
    completedCount: completed.length,
    recommendedLessons: incompleteLessons,
  };
});

/**
 * Returns a localized daily legal awareness tip digest (English or Tamil).
 */
exports.sendDailyTipDigest = onCall(async (request) => {
  const lang = request.data?.language === "ta" ? "ta" : "en";
  const tip =
    lang === "ta"
      ? {
          title: "TASL சான்றளிப்பை எப்போதும் பயன்படுத்துங்கள்",
          body: "கிரியேட்டிவ் காமன்ஸ் படைப்புகளைப் பகிரும்போது தலைப்பு, ஆசிரியர், ஆதாரம் மற்றும் உரிமத்தைக் குறிப்பிடவும்.",
        }
      : {
          title: "Always Credit Using TASL",
          body: "Include Title, Author, Source link, and License code whenever reusing Creative Commons material.",
        };

  return { language: lang, tip };
});
