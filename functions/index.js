const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");
const { Resend } = require("resend");

const resend = new Resend(process.env.RESEND_API_KEY);
const FROM_EMAIL = process.env.FROM_EMAIL || "SafeSolo <onboarding@resend.dev>";

exports.sendSosEmail = onDocumentCreated(
  "sos_requests/{requestId}",
  async (event) => {
    try {
      const snap = event.data;
      if (!snap) {
        logger.error("No snapshot data found.");
        return;
      }

      const data = snap.data();

      const recipients = data.recipients || [];
      if (!Array.isArray(recipients) || recipients.length === 0) {
        logger.error("No recipients found.");
        await snap.ref.update({
          status: "failed",
          errorMessage: "No recipients found",
        });
        return;
      }

      const userName = data.userName || "SafeSolo User";
      const type = data.type || "unknown";
      const context = data.context || "No context provided";
      const lat = data.latitude;
      const lng = data.longitude;
      const sessionId = data.sessionId || "N/A";

      const locationLink =
        lat != null && lng != null
          ? `https://maps.google.com/?q=${lat},${lng}`
          : "Location unavailable";

      const html = `
        <h2>🚨 SafeSolo SOS Alert</h2>
        <p><strong>User:</strong> ${userName}</p>
        <p><strong>Type:</strong> ${type}</p>
        <p><strong>Context:</strong> ${context}</p>
        <p><strong>Current Location:</strong> <a href="${locationLink}">${locationLink}</a></p>
        <p><strong>Live Session ID:</strong> ${sessionId}</p>
        <p>This user may be in danger. Please check on them immediately.</p>
      `;

      const result = await resend.emails.send({
        from: FROM_EMAIL,
        to: recipients,
        subject: "🚨 SafeSolo SOS Alert",
        html,
      });

      logger.info("SOS email sent", result);

      await snap.ref.update({
        status: "sent",
        sentAt: new Date(),
      });
    } catch (error) {
      logger.error("Failed to send SOS email", error);

      if (event.data?.ref) {
        await event.data.ref.update({
          status: "failed",
          errorMessage: String(error),
        });
      }
    }
  }
);