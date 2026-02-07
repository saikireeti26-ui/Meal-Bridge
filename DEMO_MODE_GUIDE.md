# Meal Bridge - Demo Mode (No Authentication)

## 🎉 Application is Running!

### ✅ **Access the Application**

**Frontend URL**: `http://localhost:5173`

Open this in your browser to see the Meal Bridge platform!

---

## 📝 **Demo Mode Features**

### **No Login Required!**
- Toggle between **Donor View** and **Needy View** using the buttons at the top
- Create food listings without authentication
- Browse and search available food
- Test all features instantly

---

## 🍽️ **Donor View - How to Use**

1. **Click "Donor View" button** at the top
2. **Create a Food Listing**:
   - Click "+ Create New Listing"
   - Fill in the form:
     - **Title**: e.g., "Surplus Rice and Curry"
     - **Food Type**: e.g., "Vegetarian"
     - **Quantity**: e.g., `10` kg
     - **Unit Price**: e.g., `20` ₹/kg (Total will auto-calculate)
     - **Donor Type**: Select from dropdown
     - **Pincode**: e.g., `560001`
     - **Expiry Date/Time**: Select future date
     - **Pickup Start/End**: Select date range
     - **Description**: Brief description
   - Click "Create Listing"

3. **View Your Listings**:
   - See all created listings in the grid below
   - Check status (Available, Claimed, Donated)
   - View statistics in the top cards

---

## 🤝 **Needy View - How to Use**

1. **Click "Needy View" button** at the top
2. **Search for Food**:
   - Enter **Pincode**: e.g., `560001`
   - Select **Donor Type** (optional)
   - Enter **Food Type** (optional)
   - Click "🔍 Search"

3. **Browse Available Food**:
   - See all matching food donations
   - View details: quantity, price, location, expiry
   - Click "🤝 Claim This Food" to place an order

4. **View Your Orders**:
   - Scroll down to see "My Orders" section
   - Check payment status and collection details

---

## 🎨 **Features You'll See**

### **Beautiful UI**
- ✅ Gradient backgrounds
- ✅ Smooth animations
- ✅ Responsive cards
- ✅ Color-coded statistics
- ✅ Interactive buttons

### **Real-Time Updates**
- ✅ Listings appear immediately after creation
- ✅ Statistics update automatically
- ✅ Search results update on filter change

### **Pincode-Based Matching**
- ✅ Find food in your area
- ✅ No GPS tracking needed
- ✅ Privacy-friendly

---

## 🔧 **Quick Test Scenario**

### **Test the Complete Flow:**

1. **Start in Donor View**
   - Create a listing with pincode `560001`
   - Note the listing appears in the grid

2. **Switch to Needy View**
   - Search with pincode `560001`
   - You should see the listing you just created
   - Click "Claim This Food"

3. **Switch back to Donor View**
   - The listing status should update

---

## 📊 **What Each Dashboard Shows**

### **Donor Dashboard (🍽️)**
- **Statistics Cards**:
  - Total Listings (green)
  - Available (blue)
  - Donated (purple)
- **Create Form**: Add new food listings
- **Listings Grid**: All your donations

### **Needy Dashboard (🤝)**
- **Statistics Cards**:
  - Available Food (orange)
  - My Orders (green)
  - Your Pincode (purple)
- **Search Filters**: Find food by location
- **Available Food Grid**: Browse donations
- **My Orders**: Track your claims

---

## 💡 **Tips**

- **Use realistic data** for better testing
- **Try different pincodes** to test filtering
- **Create multiple listings** to see the grid view
- **Toggle between views** to see both perspectives
- **Check the statistics** update in real-time

---

## 🎯 **Sample Data to Try**

### **Listing 1:**
- Title: "Surplus Biryani"
- Food Type: "Non-Vegetarian"
- Quantity: 15 kg
- Unit Price: 25 ₹/kg
- Pincode: 560001
- Donor Type: Corporate Canteen

### **Listing 2:**
- Title: "Fresh Vegetables"
- Food Type: "Vegetarian"
- Quantity: 8 kg
- Unit Price: 10 ₹/kg
- Pincode: 560002
- Donor Type: Small Function/Event

### **Listing 3:**
- Title: "Bread and Pastries"
- Food Type: "Vegetarian"
- Quantity: 5 kg
- Unit Price: 15 ₹/kg
- Pincode: 560001
- Donor Type: Corporate Restaurant

---

## 🚀 **Both Servers Running**

✅ **Backend**: `http://localhost:8000` (Django API)  
✅ **Frontend**: `http://localhost:5173` (React App)

---

## 🎉 **Enjoy Testing Meal Bridge!**

The platform is now ready to help reduce food waste by connecting donors with those in need! 🍽️♻️
