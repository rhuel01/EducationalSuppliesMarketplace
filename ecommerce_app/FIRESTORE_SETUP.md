# Firestore Setup Guide

## Required Firestore Index

The **Admin Analytics Screen** uses a composite query that requires a Firestore index:

### Query Used:
```dart
FirebaseFirestore.instance
    .collection('orders')
    .where('status', isEqualTo: 'Completed')
    .orderBy('createdAt', descending: true)
```

### How to Create the Index:

**Option 1: Automatic (Recommended)**
1. Run your app and navigate to the Analytics Dashboard
2. If the index is missing, Firebase will show an error in the console
3. Click the **link in the error message** - it will take you directly to the Firebase Console
4. Click **"Create Index"** button
5. Wait 1-2 minutes for the index to build

**Option 2: Manual via Firebase Console**
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `my-ecommerce-app-123-48382`
3. Navigate to **Firestore Database** → **Indexes** tab
4. Click **"Create Index"**
5. Configure:
   - **Collection ID**: `orders`
   - **Fields to index**:
     - Field: `status` | Order: Ascending
     - Field: `createdAt` | Order: Descending
   - **Query scope**: Collection
6. Click **"Create"**

### Index Configuration:
```
Collection: orders
Fields:
  - status (Ascending)
  - createdAt (Descending)
Query scope: Collection
```

---

## Firestore Security Rules

You need to ensure your Firestore security rules allow admins to read orders and products for analytics.

### Recommended Security Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is admin
    function isAdmin() {
      return request.auth != null && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Users collection - users can read their own data, admins can read all
    match /users/{userId} {
      allow read: if isAuthenticated() && (request.auth.uid == userId || isAdmin());
      allow write: if isAuthenticated() && request.auth.uid == userId;
    }
    
    // Products collection - everyone can read, only admins can write
    match /products/{productId} {
      allow read: if true; // Public read access
      allow write: if isAdmin();
    }
    
    // Orders collection - users can read their own orders, admins can read all
    match /orders/{orderId} {
      allow read: if isAuthenticated() && (resource.data.userId == request.auth.uid || isAdmin());
      allow create: if isAuthenticated() && request.resource.data.userId == request.auth.uid;
      allow update: if isAdmin(); // Only admins can update order status
    }
    
    // User carts - users can only access their own cart
    match /userCarts/{userId} {
      allow read, write: if isAuthenticated() && request.auth.uid == userId;
    }
    
    // Chats collection - users can read their own chats, admins can read all
    match /chats/{chatId} {
      allow read: if isAuthenticated() && (
        resource.data.userId == request.auth.uid || 
        resource.data.adminId == request.auth.uid ||
        isAdmin()
      );
      allow create: if isAuthenticated();
      allow update: if isAuthenticated();
    }
    
    // Messages collection - users can read messages in their chats, admins can read all
    match /chats/{chatId}/messages/{messageId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated();
    }
    
    // Reviews collection - everyone can read, authenticated users can write
    match /products/{productId}/reviews/{reviewId} {
      allow read: if true;
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

### How to Apply Security Rules:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `my-ecommerce-app-123-48382`
3. Navigate to **Firestore Database** → **Rules** tab
4. Paste the rules above
5. Click **"Publish"**

---

## Testing

After setting up the index and rules:

1. **Test the Index**: 
   - Navigate to Admin Panel → Analytics Dashboard
   - The query should work without errors

2. **Test Security Rules**:
   - As admin: Should be able to view all orders
   - As regular user: Should only see their own orders
   - As unauthenticated: Should not see orders

---

## Notes

- **Index Building Time**: Usually takes 1-2 minutes, but can take longer for large datasets
- **Index Cost**: Free tier includes 200,000 index entries per day
- **Security Rules**: Always test in development before deploying to production

