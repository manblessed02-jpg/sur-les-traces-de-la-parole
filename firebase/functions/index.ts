// Cloud Functions (TypeScript) pour la validation serveur du multijoueur.
// Exécutable gratuitement en local via : firebase emulators:start

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

export const submitServerRoll = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Connexion requise.");
  }

  const uid = context.auth.uid;
  const roomCode = String(data.roomCode || "").trim().toUpperCase();
  const expectedVersion = Number(data.expectedVersion || 0);

  const roomRef = db.collection("rooms").doc(roomCode);

  return db.runTransaction(async (tx) => {
    const snap = await tx.get(roomRef);
    if (!snap.exists) {
      throw new functions.https.HttpsError("not-found", "Salle introuvable.");
    }

    const room = snap.data()!;
    if (room.status !== "playing") {
      throw new functions.https.HttpsError("failed-precondition", "Partie inactive.");
    }
    if (room.version !== expectedVersion) {
      throw new functions.https.HttpsError("aborted", "Conflit de version.");
    }

    const players = room.players as Array<Record<string, unknown>>;
    const turnIdx = Number(room.currentTurnIndex || 0) % players.length;
    const active = players[turnIdx];

    if (active.uid !== uid) {
      throw new functions.https.HttpsError("permission-denied", "Pas votre tour.");
    }

    const d1 = Math.floor(Math.random() * 6) + 1;
    const d2 = Math.floor(Math.random() * 6) + 1;
    const rawPos = Number(active.position || 0) + d1 + d2;
    const passedStart = rawPos >= 40;
    active.position = rawPos % 40;
    if (passedStart) {
      active.knowledgePoints = Number(active.knowledgePoints || 30) + 5;
    }

    const nextTurnIndex = (turnIdx + 1) % players.length;
    const nextVersion = Number(room.version || 1) + 1;

    tx.update(roomRef, {
      players,
      lastDie1: d1,
      lastDie2: d2,
      currentTurnIndex: nextTurnIndex,
      version: nextVersion,
      lastActionMessage: `${active.pseudo} a lancé ${d1}+${d2}`,
    });

    return { d1, d2, version: nextVersion };
  });
});
