const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

/**
 * Quand quelqu'un envoie un petit mot (nudge), l'autre reçoit une push
 * notification — même si l'app est fermée.
 * DEPLOYER UNE FOIS : npm --prefix functions run deploy
 */
exports.onNudgeCreated = onDocumentCreated(
  "couples/{coupleId}/nudges/{nudgeId}",
  async (event) => {
    const nudge = event.data.data();
    const coupleId = event.params.coupleId;

    const coupleSnap = await getFirestore()
      .collection("couples")
      .doc(coupleId)
      .get();
    const tokens = Object.values(coupleSnap.data().tokens || {});

    const sender = nudge.from || "Ta moitié";
    const message = nudge.message || "";

    const payload = {
      notification: {
        title: `💚 ${sender} pense à toi`,
        body: message,
      },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    };

    const results = await getMessaging().sendEachForMulticast({
      tokens,
      ...payload,
    });

    // Nettoie les tokens invalides.
    const db = getFirestore();
    const invalid = [];
    results.responses.forEach((resp, i) => {
      if (!resp.success) invalid.push(Object.keys(coupleSnap.data().tokens || {})[i]);
    });
    if (invalid.length > 0) {
      const update = {};
      invalid.forEach((uid) => {
        update[`tokens.${uid}`] = FieldValue.delete();
      });
      await db.collection("couples").doc(coupleId).update(update);
    }
  }
);

/**
 * Rappel "on se voit bientôt" : quand un événement est créé, envoie une notif
 * immédiate aux deux membres pour prévenir.
 */
exports.onEventCreated = onDocumentCreated(
  "couples/{coupleId}/events/{eventId}",
  async (event) => {
    const ev = event.data.data();
    const coupleId = event.params.coupleId;

    const coupleSnap = await getFirestore()
      .collection("couples")
      .doc(coupleId)
      .get();
    const tokens = Object.values(coupleSnap.data().tokens || {});

    const date = ev.date ? ev.date.toDate() : null;
    const when = date
      ? date.toLocaleDateString("fr-FR", {
          weekday: "long",
          day: "numeric",
          month: "long",
        })
      : "";

    const payload = {
      notification: {
        title: "📅 Nouveau moment ensemble !",
        body: `${ev.title || "Rendez-vous"} — ${when}`,
      },
      android: { priority: "high" },
      apns: { payload: { aps: { sound: "default" } } },
    };

    await getMessaging().sendEachForMulticast({ tokens, ...payload });
  }
);
