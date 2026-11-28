importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: "AIzaSyCan0xVEBdWQysN0Tbf9YASAzBbi-qHS6Q",
    authDomain: "bulkify-70c28.firebaseapp.com",
    projectId: "bulkify-70c28",
    storageBucket: "bulkify-70c28.firebasestorage.app",
    messagingSenderId: "304750331007",
    appId: "1:304750331007:web:5cfe774fc867024329ab4a",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
    console.log("[firebase-messaging-sw.js] Background message received:", payload);
    const data = payload.data || {};
    const notification = payload.notification || {};

    const notificationTitle = notification.title ||
        data.title ||
        (data.state === "picked_up" ? "Order Picked Up" : "Bulkify Notification");

    const notificationBody = notification.body ||
        data.body ||
        data.message ||
        (data.ordernumber
            ? `Order #${data.ordernumber} has been picked up by the driver.`
            : "Driver has confirmed pickup for an order.");

    const notificationOptions = {
        body: notificationBody,
        icon: notification.icon || "/favicon.png",
        data: data,
    };
    self.registration.showNotification(notificationTitle, notificationOptions);
});
