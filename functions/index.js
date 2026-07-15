const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

// Habilitar a un usuario para usar la app (claim isolcruz.almuerzo)
exports.enableUserAccess = functions.https.onCall(async (data, context) => {
  // Verificar que el solicitante está autenticado
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Debes iniciar sesión para realizar esta acción."
    );
  }

  // Verificar que el solicitante es un administrador
  if (context.auth.token.role !== "admin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Solo los administradores pueden habilitar usuarios."
    );
  }

  const uid = data.uid;
  if (!uid) {
    throw new functions.https.HttpsError("invalid-argument", "El UID es requerido.");
  }

  try {
    const userRef = admin.firestore()
      .collection("isolcruz")
      .doc("almuerzos")
      .collection("users")
      .doc(uid);

    // Englobamos la actualización de base de datos en una transacción
    await admin.firestore().runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);
      if (!userDoc.exists) {
        throw new functions.https.HttpsError("not-found", "El usuario no existe en la base de datos.");
      }

      transaction.update(userRef, {
        hasAppAccess: true,
        updated_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    // Obtener los claims actuales
    const userRecord = await admin.auth().getUser(uid);
    const currentClaims = userRecord.customClaims || {};

    // Agregar el nuevo claim manteniendo los anteriores
    await admin.auth().setCustomUserClaims(uid, {
      ...currentClaims,
      "isolcruz.almuerzo": true,
    });

    return { message: `Usuario ${uid} habilitado con éxito.` };
  } catch (error) {
    console.error("Error habilitando usuario:", error);
    throw new functions.https.HttpsError("internal", error.message || "Error al procesar la solicitud.");
  }
});

// Convertir a un usuario en administrador (claim role: admin)
exports.makeUserAdmin = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Debes iniciar sesión.");
  }

  // Verificar que el solicitante ya sea un admin
  if (context.auth.token.role !== "admin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Solo los administradores pueden asignar el rol de admin."
    );
  }

  const uid = data.uid;
  if (!uid) {
    throw new functions.https.HttpsError("invalid-argument", "El UID es requerido.");
  }

  try {
    const userRecord = await admin.auth().getUser(uid);
    const currentClaims = userRecord.customClaims || {};

    await admin.auth().setCustomUserClaims(uid, {
      ...currentClaims,
      role: "admin",
      "isolcruz.almuerzo": true, // Un admin también puede solicitar almuerzos
    });

    return { message: `Rol de admin asignado al usuario ${uid}.` };
  } catch (error) {
    console.error("Error haciendo admin:", error);
    throw new functions.https.HttpsError("internal", "Error al procesar la solicitud.");
  }
});

// Deshabilitar a un usuario para usar la app (eliminar claim isolcruz.almuerzo)
exports.disableUserAccess = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Debes iniciar sesión para realizar esta acción."
    );
  }

  const uid = data.uid;
  if (!uid) {
    throw new functions.https.HttpsError("invalid-argument", "El UID es requerido.");
  }

  // Permitir que el mismo usuario o un administrador realice la acción
  if (context.auth.uid !== uid && context.auth.token.role !== "admin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "No tienes permisos para realizar esta acción."
    );
  }

  try {
    const userRecord = await admin.auth().getUser(uid);
    const currentClaims = userRecord.customClaims || {};

    // Crear un nuevo objeto de claims sin 'isolcruz.almuerzo' ni roles
    const newClaims = { ...currentClaims };
    delete newClaims["isolcruz.almuerzo"];
    
    // Si queremos también quitarle el rol de admin por si era uno
    if (newClaims["role"] === "admin") {
      delete newClaims["role"];
    }

    await admin.auth().setCustomUserClaims(uid, newClaims);

    return { message: `Acceso removido exitosamente para el usuario ${uid}.` };
  } catch (error) {
    console.error("Error removiendo acceso:", error);
    throw new functions.https.HttpsError("internal", "Error al procesar la solicitud.");
  }
});


