const {onDocumentUpdated} = require("firebase-functions/v2/firestore");
const {setGlobalOptions} = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();

setGlobalOptions({
  maxInstances: 10,
});

exports.sendNewsNotification = onDocumentUpdated(
  "news/{newsId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    // Status didn't change
    if (before.status === after.status) {
      return;
    }

    // Only Approved or Rejected
    if (
      after.status !== "Approved" &&
      after.status !== "Rejected"
    ) {
      return;
    }

    const reporterId = after.reporterId;

    const userDoc = await admin
      .firestore()
      .collection("users")
      .doc(reporterId)
      .get();

    if (!userDoc.exists) {
      console.log("User not found");
      return;
    }

    const userData = userDoc.data();

    if (!userData.fcmToken) {
      console.log("FCM Token not found");
      return;
    }
    const message = {
      token: userData.fcmToken,
      notification: {
        title: after.status === "Approved"
          ? "News Approved ✅"
          : "News Rejected ❌",

        body: after.status === "Approved"
          ? `Your news "${after.title}" has been approved.`
          : `Your news "${after.title}" has been rejected.`,
      },

      data: {
        newsId: after.id,
        status: after.status,
        click_action: "FLUTTER_NOTIFICATION_CLICK",
      },
    };

    try {
      await admin.messaging().send(message);
      console.log("Notification sent successfully.");
    } catch (error) {
      console.error("Error sending notification:", error);
    }
  }
);