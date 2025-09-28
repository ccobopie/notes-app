const functions = require('firebase-functions');
const admin = require('firebase-admin');
const OpenAI = require('openai');

admin.initializeApp();
const db = admin.firestore();

// ⚠️ Inserta aquí tu API Key de OpenAI
const openai = new OpenAI({
  apiKey: "TU_API_KEY_DE_OPENAI_AQUI"
});

// Devuelve todas las notas del usuario autenticado
exports.getUserNotes = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User not authenticated');
  }

  const uid = context.auth.uid;

  const snap = await db
    .collection('notes')
    .where('userId', '==', uid)
    .orderBy('createdAt', 'desc')
    .get();

  const notes = snap.docs.map(d => ({ id: d.id, ...d.data() }));
  return { notes };
});

// Resume una nota con OpenAI
exports.summarizeNote = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User not authenticated');
  }
  const noteId = data && data.noteId;
  if (!noteId) {
    throw new functions.https.HttpsError('invalid-argument', 'noteId is required');
  }

  const doc = await db.collection('notes').doc(noteId).get();
  if (!doc.exists) {
    throw new functions.https.HttpsError('not-found', 'Note not found');
  }

  const note = doc.data();
  if (note.userId !== context.auth.uid) {
    throw new functions.https.HttpsError('permission-denied', 'Not your note');
  }

  const prompt = `Summarize this note in one or two sentences:\n\n${note.text}`;

  const completion = await openai.chat.completions.create({
    model: "gpt-4o-mini",
    messages: [{ role: "user", content: prompt }],
  });

  const summary = completion.choices?.[0]?.message?.content || '';
  return { summary };
});
