const { onCall } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const nodemailer = require("nodemailer");

initializeApp();
const db = getFirestore();

// -------------------------------
// EMAIL TRANSPORTER (shared)
// -------------------------------
const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "parinasrenz@gmail.com",
    pass: "mgueapzzxlbsnmmn", // App password
  },
});

// -------------------------------
// SEND OTP FUNCTION
// -------------------------------
exports.sendOTP = onCall(
  { region: "asia-southeast1" },
  async (request) => {
    const email = request.data.email;

    if (!email) {
      return { error: "Email is required" };
    }

    const otp = Math.floor(100000 + Math.random() * 900000).toString();

    await db.collection("otps").doc(email).set({
      otp: otp,
      createdAt: FieldValue.serverTimestamp(),
    });

    const mailOptions = {
      from: "log_in <parinasrenz@gmail.com>",
      to: email,
      subject: "Your Verification Code",
      text: "Your verification code is: " + otp,
    };

    await transporter.sendMail(mailOptions);

    return { success: true };
  }
);

// -------------------------------
// SEND LOGIN SUCCESS EMAIL
// -------------------------------
exports.sendLoginEmail = onCall(
  { region: "asia-southeast1" },
  async (request) => {
    const email = request.data.email;

    if (!email) {
      return { error: "Email is required" };
    }

    const mailOptions = {
      from: "log_in <parinasrenz@gmail.com>",
      to: email,
      subject: "Login Successful",
      text: `Hello! You have successfully logged in to your account.`,
    };

    try {
      await transporter.sendMail(mailOptions);
      return { success: true };
    } catch (error) {
      return { success: false, error: error.toString() };
    }
  }
);