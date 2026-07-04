const admin = require("firebase-admin");

admin.initializeApp({
  projectId: "my-apps-5d107",
});

async function makeAdmin() {
  const email = "victobasco@gmail.com";
  try {
    const userRecord = await admin.auth().getUserByEmail(email);
    const currentClaims = userRecord.customClaims || {};

    await admin.auth().setCustomUserClaims(userRecord.uid, {
      ...currentClaims,
      role: "admin",
      "isolcruz.almuerzo": true,
    });
    console.log(`Successfully updated claims for ${email}`);
    process.exit(0);
  } catch (error) {
    console.error("Error:", error);
    process.exit(1);
  }
}

// makeAdmin();
