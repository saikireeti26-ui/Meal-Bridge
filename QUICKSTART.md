# Meal Bridge - Quick Start Guide

## 🚀 Getting Started in 5 Minutes

### Prerequisites
- Python 3.10 or higher
- Node.js 16 or higher
- npm or yarn

### Option 1: Automated Setup (Recommended)

#### Backend Setup
```powershell
# Run from the project root directory
.\setup-backend.ps1
```

#### Frontend Setup
```powershell
# Run from the project root directory
.\setup-frontend.ps1
```

### Option 2: Manual Setup

#### Backend Setup

1. **Navigate to backend directory**
```bash
cd "Meal Bridge/Food"
```

2. **Create and activate virtual environment**
```bash
python -m venv venv
venv\Scripts\activate  # Windows
source venv/bin/activate  # Mac/Linux
```

3. **Install dependencies**
```bash
pip install -r requirements.txt
```

4. **Setup environment variables**
```bash
# Copy .env.example to .env
copy .env.example .env  # Windows
cp .env.example .env    # Mac/Linux

# Edit .env and add your credentials
```

5. **Run migrations**
```bash
python manage.py makemigrations
python manage.py migrate
```

6. **Create superuser (optional)**
```bash
python manage.py createsuperuser
```

7. **Start the backend server**
```bash
python manage.py runserver
```

Backend will run at: `http://localhost:8000`

#### Frontend Setup

1. **Navigate to frontend directory**
```bash
cd frontend
```

2. **Install dependencies**
```bash
npm install
```

3. **Start the development server**
```bash
npm run dev
```

Frontend will run at: `http://localhost:5173`

## 📝 First Steps

### 1. Register as a Donor (Restaurant/Canteen)
- Open `http://localhost:5173`
- Click "Register"
- Select "Donor" type
- Fill in your details including pincode
- Check "Subscription-based" if you're a corporate entity
- Submit the form

### 2. Create a Food Listing
- After login, you'll see the Donor Dashboard
- Click "+ Create New Listing"
- Fill in food details:
  - Title (e.g., "Surplus Rice and Curry")
  - Food Type (e.g., "Vegetarian")
  - Quantity in kg
  - Unit price (minimal pricing)
  - Donor type (Corporate Canteen, Restaurant, etc.)
  - Pincode
  - Expiry date and pickup times
- Submit the listing

### 3. Register as Needy/NGO
- Open a new incognito window or logout
- Click "Register"
- Select "Needy/NGO" type
- Fill in your details including pincode
- Submit the form

### 4. Browse and Claim Food
- After login, you'll see the Needy Dashboard
- Use filters to search by:
  - Pincode (your area)
  - Donor type
  - Food type
- Click "Claim This Food" on any available listing
- Complete the payment process

## 🔑 Key Features

### Pincode-Based Matching
- Donors and needies are matched based on pincode
- No GPS tracking required
- Simple and privacy-friendly

### Subscription Models
- **Subscription-based**: Corporate canteens, restaurants, poultries
- **Direct**: Small functions, events, birthday parties

### Donor Types
1. **Corporate Canteen** - Daily surplus food
2. **Corporate Restaurant** - Excess prepared food
3. **Small Function/Event** - One-time event surplus
4. **Poultry/Animal Waste** - Animal feed waste

## 🎨 UI Features

- **Beautiful Animated Login** - Engaging blob animations
- **Responsive Design** - Works on all devices
- **Real-time Updates** - See available food instantly
- **Status Tracking** - Track your orders and donations
- **Stats Dashboard** - View your impact

## 🔧 Troubleshooting

### Backend Issues

**Problem**: `ModuleNotFoundError`
**Solution**: Make sure virtual environment is activated and dependencies are installed

**Problem**: Database errors
**Solution**: Run migrations again:
```bash
python manage.py makemigrations
python manage.py migrate
```

### Frontend Issues

**Problem**: `Cannot find module`
**Solution**: Delete `node_modules` and reinstall:
```bash
rm -rf node_modules
npm install
```

**Problem**: API connection errors
**Solution**: Make sure backend is running on `http://localhost:8000`

## 📚 API Documentation

Once the backend is running, visit:
- Swagger UI: `http://localhost:8000/swagger/`
- ReDoc: `http://localhost:8000/redoc/`

## 🌟 Next Steps

1. **Customize**: Update colors and branding in `tailwind.config.js`
2. **Deploy**: Follow deployment guides for production
3. **Integrate**: Add payment gateway credentials
4. **Extend**: Add new features like notifications

## 💡 Tips

- Use realistic data when testing
- Test both donor and needy workflows
- Check the admin panel at `http://localhost:8000/admin/`
- Monitor console for any errors

## 📞 Need Help?

- Check the main README.md for detailed documentation
- Review the code comments
- Create an issue if you find bugs

---

**Happy Coding! Let's reduce food waste together! 🍽️♻️**
