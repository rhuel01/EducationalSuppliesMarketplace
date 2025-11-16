# Educational Supplies Marketplace - Complete App Review & User Guide

<!-- 
  This document provides a comprehensive guide for users and administrators on how to use the Educational Supplies Marketplace app.
  It includes step-by-step instructions, feature explanations, and technical documentation.
  Use this guide to understand all app features and functionality.
-->

## Application Overview

**App Name:** Educational Supplies Marketplace  
**Platform:** Flutter (Cross-platform: Android, iOS, Web)  
**Backend:** Firebase (Authentication, Firestore Database, Cloud Storage)  
**Purpose:** E-commerce platform for buying and selling educational supplies

---

## Core Features Summary

### For Regular Users:
1. **Authentication System** (Login/Signup)
2. **Product Browsing** (Search, Filter, Sort)
3. **Shopping Cart** (Multi-item selection)
4. **Payment Processing** (Multiple payment methods)
5. **Order Management** (Order history, tracking)
6. **Wishlist** (Save favorite products)
7. **Chat Support** (Real-time messaging with admin)
8. **Notifications** (Order updates, messages)
9. **Purchase History** (View purchased products)
10. **Product Reviews** (View ratings and reviews)

### For Admin Users:
1. **Product Management** (Add, Edit, Delete products)
2. **Order Management** (View, Update order status)
3. **Analytics Dashboard** (Revenue, sales, top products)
4. **Customer Chat Support** (Respond to user inquiries)
5. **Stock Management** (Track inventory)

---

## USER GUIDE - How to Use the App

### 1. Getting Started

#### **Registration & Login**
- **First Time Users:**
  1. Open the app
  2. Tap "Sign Up" on the login screen
  3. Enter your email and password
  4. Complete registration
  5. You'll be automatically logged in

- **Returning Users:**
  1. Open the app
  2. Enter your email and password
  3. Tap "Login"
  4. You'll be redirected to the home screen

**Note:** Admins cannot purchase products - they have access to the Admin Panel instead.

---

### 2. Home Screen - Browsing Products

#### **Navigation Bar (Bottom)**
The app has 5 main sections accessible via bottom navigation:
- **Home** - Browse products
- **Cart** - View your shopping cart
- **Wishlist** - Saved favorite products
- **Orders** - Order history
- **Profile** - Account settings

#### **Product Browsing Features**

**Search Products:**
1. Tap the search icon in the top-right corner
2. Enter product name in the search dialog
3. Products matching your search will appear
4. Tap "Clear" to reset search

**Filter by Category:**
1. Scroll to see category chips at the top
2. Available categories:
   - All
   - Basic School Supplies
   - Writing Supplies
   - Paper & Notebooks
   - Organizational Supplies
   - Math & Science Supplies
   - Art Supplies
3. Tap a category to filter products

**Sort by Price:**
1. Tap the sort icon in the top-right
2. Choose:
   - **Low to High** - Cheapest first
   - **High to Low** - Most expensive first
   - **Clear** - Remove sorting

**Product Cards Display:**
Each product shows:
- Product image
- Product name
- Star rating (out of 5)
- Price (₱)
- Stock availability
- "Purchased: X" indicator (if you've bought it before)

---

### 3. Product Details Screen

**How to Access:**
- Tap any product card from the home screen

**Features Available:**
- **View Product Information:**
  - Large product image
  - Product name
  - Description
  - Price
  - Stock availability
  - Category
  - Average rating and review count

- **Quantity Selection:**
  - Use **(-)** button to decrease quantity
  - Use **(+)** button to increase quantity
  - Quantity cannot exceed available stock

- **Add to Cart:**
  1. Select desired quantity
  2. Tap "Add to Cart" button
  3. Product is added to your cart
  4. You'll see a confirmation message

- **Add to Wishlist:**
  - Tap the heart icon to save product
  - Tap again to remove from wishlist

**Note:** Admins see "Edit Product" button instead of quantity controls and "Add to Cart".

---

### 4. Shopping Cart

**How to Access:**
- Tap the cart icon in bottom navigation
- Or tap cart icon in top-right of home screen

**Cart Features:**

**Select Items to Purchase:**
1. Each item has a **checkbox** on the left
2. Tap checkbox or tap anywhere on the item to select
3. Selected items are highlighted in blue
4. You can select **multiple items** at once

**Quantity Management:**
- Use **(-)** button to decrease quantity
- Use **(+)** button to increase quantity
- Button is disabled when quantity reaches stock limit
- If quantity reaches 0, item is removed from cart

**Remove Items:**
- Tap the trash icon to remove item from cart

**Price Breakdown:**
- **Subtotal:** Sum of selected items
- **VAT (12%):** 12% tax on subtotal
- **Total:** Final amount including tax
- Prices show **₱0.00** in grey when no items selected

**Proceed to Payment:**
1. Select at least one item (checkbox must be checked)
2. Review the total price
3. Tap "Proceed to Payment" button
4. Button shows item count if multiple selected (e.g., "Proceed to Payment (2 items)")
5. Button is disabled if no items selected

---

### 5. Payment Screen

**Payment Process:**
1. Review the total amount displayed
2. Select payment method:
   - **Credit/Debit Card**
   - **GCash**
   - **Bank Transfer**
3. Tap "Pay Now" button
4. Wait 3 seconds (simulated payment processing)
5. Order is automatically placed
6. Selected items are removed from cart
7. You're redirected to Order Success screen

**What Happens:**
- Order is created in Firestore
- Product stock is automatically reduced
- Order status is set to "Pending"
- You receive a notification

---

### 6. Order Management

#### **Order History Screen**
**How to Access:**
- Tap "Orders" in bottom navigation

**Features:**
- View all your orders
- Orders sorted by newest first
- Each order shows:
  - Order ID (first 8 characters)
  - Date and time
  - Status (Pending, Processing, Shipped, Delivered, Completed)
  - Total amount
  - Number of items

**Order Status Colors:**
- **Pending** - Orange
- **Processing** - Blue
- **Shipped** - Purple
- **Delivered** - Green
- **Completed** - Teal
- **Cancelled** - Red

**View Order Details:**
- Tap any order to see:
  - Full order ID
  - All products in the order
  - Quantity and price per item
  - Order total breakdown

#### **My Purchased Products**
**How to Access:**
- From Profile screen, tap "My Purchased Products"

**Features:**
- Grid view of all products you've purchased
- Shows total quantity purchased per product
- Green checkmark with "Purchased: X" indicator
- Tap product to view details

---

### 7. Wishlist

**How to Access:**
- Tap "Wishlist" in bottom navigation

**Features:**
- View all saved products
- Products displayed in grid format
- Tap product to view details
- Remove from wishlist by tapping heart icon again

---

### 8. Chat Support

**How to Access:**
- Tap chat icon in top-right of home screen
- Or from Profile screen

**Features:**
- Real-time messaging with admin
- Send text messages
- View message history
- Messages are timestamped
- Your messages appear on the right (blue)
- Admin messages appear on the left (grey)

**How to Use:**
1. Type your message in the text field
2. Tap send button
3. Wait for admin response
4. View conversation history

---

### 9. Notifications

**How to Access:**
- Tap notification bell icon in top-right of home screen
- Red badge shows unread count

**Notification Types:**
- Order status updates
- New messages from admin
- Important announcements

**Features:**
- View all notifications
- Unread notifications are highlighted
- Tap notification to view details
- Notifications are automatically marked as read when viewed

---

### 10. Profile Screen

**How to Access:**
- Tap "Profile" in bottom navigation

**Features:**
- View your email address
- **My Purchased Products** - View purchase history
- **Order History** - View all orders
- **Chat Support** - Access customer support
- **Logout** - Sign out of your account

---

## ADMIN GUIDE - How to Use Admin Features

### 1. Admin Access

**How to Become Admin:**
- Admin role is set in Firebase Firestore
- User document must have `role: 'admin'` field
- Admins cannot purchase products
- Admins see "Admin Panel" button in home screen

---

### 2. Admin Panel

**How to Access:**
- Tap "Admin Panel" button on home screen
- Or navigate from profile (if admin)

**Main Features:**
1. **Manage All Orders** - View and update orders
2. **Analytics Dashboard** - View business metrics
3. **Customer Chat** - Respond to user messages
4. **Add New Product** - Create new products

---

### 3. Product Management

#### **Add New Product**

**Steps:**
1. In Admin Panel, tap "Add New Product" button
2. Fill in the form:
   - **Product Name** (required)
   - **Description** (required)
   - **Price** (required, must be > 0)
   - **Image URL** (required, must be valid URL)
   - **Stock Quantity** (required, must be ≥ 0)
   - **Category** (required, select from dropdown)
3. Tap "Upload Product" button
4. Wait for confirmation
5. Product appears in home screen immediately

**Categories Available:**
- Basic School Supplies
- Writing Supplies
- Paper & Notebooks
- Organizational Supplies
- Math & Science Supplies
- Art Supplies

**Validation:**
- All fields are required
- Price must be greater than 0
- Stock must be 0 or greater
- Image URL must be valid (starts with http/https)

#### **Edit Product**

**Steps:**
1. Go to Product Detail screen (tap any product)
2. Tap "Edit Product" button (admins only)
3. Modify product details:
   - Name
   - Description
   - Price
   - Image URL
   - Stock
   - Category
4. Tap "Update Product"
5. Changes are saved immediately

#### **Delete Product**

**Steps:**
1. Go to Product Detail screen
2. Tap "Delete Product" button (admins only)
3. Confirm deletion
4. Product is removed from database

---

### 4. Order Management

#### **View All Orders**

**How to Access:**
- From Admin Panel, tap "Manage All Orders"

**Features:**
- View all orders from all users
- Orders sorted by newest first
- Each order shows:
  - Order ID
  - User ID
  - Date and time
  - Status
  - Total amount
  - Number of items

#### **Update Order Status**

**Steps:**
1. In "Manage All Orders" screen, tap any order
2. View order details:
   - User information
   - All products in order
   - Order totals
   - Current status
3. Tap "Update Status" button
4. Select new status from dropdown:
   - Pending
   - Processing
   - Shipped
   - Delivered
   - Completed
   - Cancelled
5. Tap "Update"
6. Status is updated
7. User receives notification automatically

**Status Flow:**
```
Pending → Processing → Shipped → Delivered → Completed
                ↓
            Cancelled (can happen at any stage)
```

---

### 5. Analytics Dashboard

**How to Access:**
- From Admin Panel, tap "Analytics Dashboard"

**Metrics Displayed:**

**Summary Cards:**
1. **Total Revenue** (Green)
   - Sum of all completed orders
   - Displayed in ₱ (Philippine Peso)

2. **Total Orders** (Blue)
   - Count of completed orders
   - Number only

3. **Items Sold** (Orange)
   - Total quantity of items sold
   - Across all completed orders

4. **Total Products** (Purple)
   - Current number of products in database

**Top 5 Best Selling Products:**
- Ranked by sales count
- Shows product name
- Shows number of items sold
- Color-coded ranks:
  - Gold (#1)
  - Silver (#2)
  - Bronze (#3)
  - Blue (others)

**Latest Completed Orders:**
- Last 5 completed orders
- Shows order ID, date, items, and total
- "View All" button to see more

---

### 6. Customer Chat Support

**How to Access:**
- From Admin Panel, tap "Customer Chat"

**Features:**
- View list of all users who have sent messages
- See unread message count per user
- Tap user to open chat conversation
- Send responses to user inquiries
- Real-time message updates

**How to Respond:**
1. Tap on a user from the list
2. View conversation history
3. Type your response
4. Tap send button
5. User receives notification

---

## Technical Features & Functions

### Authentication System
- **Firebase Authentication**
  - Email/Password login
  - Secure user sessions
  - Automatic session management
  - Role-based access (user/admin)

### Database Structure (Firestore)

**Collections:**
1. **users**
   - User profile data
   - Role (user/admin)
   - Email

2. **products**
   - Product details
   - Name, description, price
   - Image URL
   - Stock quantity
   - Category
   - Stock count

3. **orders**
   - Order information
   - User ID
   - Items list
   - Status
   - Totals (subtotal, VAT, total)
   - Timestamps

4. **userCarts**
   - Per-user cart data
   - Cart items
   - Synced across devices

5. **chats**
   - Chat conversations
   - User-Admin messages
   - Timestamps

6. **notifications**
   - User notifications
   - Order updates
   - Message alerts
   - Read status

### Cart Management
- **Real-time Sync:** Cart saved to Firestore
- **Multi-device:** Cart accessible from any device
- **Stock Validation:** Prevents adding more than available stock
- **Quantity Management:** Increase/decrease with stock limits
- **Multi-selection:** Select multiple items for purchase

### Payment Processing
- **Simulated Payment:** 3-second delay (mock API)
- **Payment Methods:**
  - Credit/Debit Card
  - GCash
  - Bank Transfer
- **Order Creation:** Automatic order placement
- **Stock Deduction:** Automatic inventory management

### Order Processing
- **Transaction Safety:** Firestore transactions ensure data consistency
- **Stock Verification:** Checks stock before order placement
- **Automatic Updates:** Stock reduced automatically
- **Status Tracking:** Real-time order status updates

### Image Handling
- **Image Helper:** Standardizes image URLs
- **Loading States:** Shows loading indicators
- **Error Handling:** Fallback to letter avatars
- **Network Images:** Supports HTTP/HTTPS URLs

### Notifications System
- **Real-time Updates:** Firestore listeners
- **Badge Counts:** Unread notification indicators
- **Auto-marking:** Notifications marked read when viewed
- **Order Updates:** Automatic notifications on status change

### Search & Filter
- **Real-time Search:** Instant product filtering
- **Category Filter:** Filter by product category
- **Price Sorting:** Low to High / High to Low
- **Combined Filters:** Search + Category + Sort work together

### Reviews & Ratings
- **Product Ratings:** Average rating calculation
- **Review Count:** Number of reviews displayed
- **Star Display:** Visual 5-star rating system
- **User Reviews:** Users can view product ratings

---

## UI/UX Features

### Design System
- **Color Scheme:**
  - Primary: Modern Blue (#2563EB)
  - Secondary: Teal (#14B8A6)
  - Accent: Orange (#F97316)
  - Background: Light Blue (#ADD8E6)
  - Success: Green (#10B981)
  - Error: Red (#EF4444)

### Typography
- **Font:** Google Fonts - Inter
- **Clean, modern design**
- **Readable on light blue background**

### User Experience
- **Loading Indicators:** Shows progress during operations
- **Error Handling:** User-friendly error messages
- **Confirmation Dialogs:** Important actions require confirmation
- **Snackbar Notifications:** Success/error feedback
- **Empty States:** Helpful messages when no data
- **Responsive Design:** Works on different screen sizes

---

## Data Flow

### User Purchase Flow:
```
1. Browse Products (Home Screen)
   ↓
2. View Product Details
   ↓
3. Select Quantity & Add to Cart
   ↓
4. Go to Cart & Select Items
   ↓
5. Review Price Breakdown
   ↓
6. Proceed to Payment
   ↓
7. Select Payment Method
   ↓
8. Complete Payment
   ↓
9. Order Created → Stock Reduced
   ↓
10. View Order History
```

### Admin Order Management Flow:
```
1. View All Orders (Admin Panel)
   ↓
2. Select Order
   ↓
3. Review Order Details
   ↓
4. Update Order Status
   ↓
5. User Receives Notification
   ↓
6. Status Updated in Database
```

---

## Security Features

- **Firebase Authentication:** Secure user authentication
- **Role-based Access:** Admin/user separation
- **Data Validation:** Form validation on all inputs
- **Stock Verification:** Prevents overselling
- **Transaction Safety:** Firestore transactions for critical operations
- **User Data Isolation:** Users can only access their own data

---

## Platform Support

- **Android:** Fully supported
- **iOS:** Fully supported
- **Web:** Fully supported
- **Cross-platform:** Single codebase for all platforms

---

## Performance Features

- **Lazy Loading:** Products load as needed
- **Image Caching:** Efficient image loading
- **Stream Builders:** Real-time data updates
- **Optimized Queries:** Efficient Firestore queries
- **State Management:** Provider for efficient state updates

---

## Important Notes

### For Users:
- Cart is saved automatically
- Orders cannot be cancelled by users (contact admin)
- Stock is checked in real-time
- Payment is simulated (not real payment processing)
- Notifications require internet connection

### For Admins:
- Product changes are immediate
- Order status updates send notifications automatically
- Analytics update in real-time
- Chat messages are real-time
- Stock management is automatic on orders

---

## Troubleshooting

### Common Issues:

**Cart Not Saving:**
- Check internet connection
- Ensure you're logged in
- Try logging out and back in

**Products Not Loading:**
- Check internet connection
- Verify Firebase connection
- Restart the app

**Payment Not Processing:**
- Ensure items are selected
- Check internet connection
- Verify stock availability

**Notifications Not Showing:**
- Check notification permissions
- Verify internet connection
- Check notification settings

---

## Support

**For Users:**
- Use Chat Support feature in app
- Contact admin through chat
- Check notifications for updates

**For Admins:**
- Access Admin Panel for all management features
- Use Analytics Dashboard for insights
- Manage orders and products from Admin Panel

---

## Summary

This Educational Supplies Marketplace is a complete e-commerce solution with:
- User authentication and profiles
- Product browsing and search
- Shopping cart with multi-selection
- Payment processing
- Order management
- Admin panel for management
- Analytics dashboard
- Customer support chat
- Notifications system
- Wishlist functionality
- Purchase history

The app provides a seamless shopping experience for users and comprehensive management tools for administrators.

---

**Last Updated:** 2024  
**Version:** 1.0  
**Platform:** Flutter with Firebase

