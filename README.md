# Meal Bridge - Food Waste Management Platform

## Overview
Meal Bridge is a comprehensive food waste management platform that connects food donors (corporate canteens, restaurants, events, and poultries) with those in need (NGOs and needy individuals). The platform uses pincode-based location matching to efficiently distribute surplus food and reduce waste.

## Features

### For Donors (Restaurants/Canteens)
- Create food listings with details (quantity, type, expiry, pickup times)
- Subscription-based model for corporate canteens, restaurants, and poultries
- Direct donation model for small functions and events
- Track donation history and impact
- Pincode-based location system

### For Needies/NGOs
- Browse available food donations by pincode
- Filter by donor type (corporate canteen, restaurant, events, poultry)
- Claim food and manage orders
- Track order history
- Payment integration for minimal pricing

## Technology Stack

### Backend (Django)
- Django 5.2
- Django REST Framework
- JWT Authentication
- SQLite Database (can be upgraded to PostgreSQL)
- Cloudinary for image storage
- Razorpay for payments

### Frontend (React)
- React 18
- React Router for navigation
- Axios for API calls
- Tailwind CSS for styling
- Context API for state management

## Project Structure

```
Meal bridge/
├── Meal Bridge/Food/          # Django Backend
│   ├── core/                  # User authentication & management
│   ├── listings/              # Food listings management
│   ├── orders/                # Order processing
│   ├── donations/             # Donation tracking
│   ├── analytics/             # Analytics & reporting
│   └── foodsave_config/       # Django settings
│
└── frontend/                  # React Frontend
    ├── src/
    │   ├── components/        # React components
    │   ├── pages/             # Page components
    │   ├── context/           # Context providers
    │   └── services/          # API services
    └── public/                # Static assets
```

## Installation & Setup

### Backend Setup

1. Navigate to the backend directory:
```bash
cd "Meal Bridge/Food"
```

2. Create a virtual environment:
```bash
python -m venv venv
venv\Scripts\activate  # On Windows
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Create a `.env` file with the following variables:
```env
SECRET_KEY=your-secret-key
DEBUG=True
CLOUDINARY_CLOUD_NAME=your-cloudinary-name
CLOUDINARY_API_KEY=your-cloudinary-key
CLOUDINARY_API_SECRET=your-cloudinary-secret
RAZORPAY_KEY_ID=your-razorpay-key
RAZORPAY_KEY_SECRET=your-razorpay-secret
```

5. Run migrations:
```bash
python manage.py makemigrations
python manage.py migrate
```

6. Create a superuser:
```bash
python manage.py createsuperuser
```

7. Run the development server:
```bash
python manage.py runserver
```

The backend will be available at `http://localhost:8000`

### Frontend Setup

1. Navigate to the frontend directory:
```bash
cd frontend
```

2. Install dependencies:
```bash
npm install
```

3. Start the development server:
```bash
npm run dev
```

The frontend will be available at `http://localhost:5173`

## Key Changes from GPS to Pincode

### Backend Changes:
1. **User Model**: Replaced `latitude` and `longitude` with `pincode` field
2. **FoodListing Model**: Replaced GPS coordinates with `pincode` field
3. **Added `donor_type`**: Categorizes donors (corporate canteen, restaurant, events, poultry)
4. **Added `is_subscription`**: Identifies subscription-based donors
5. **Updated Views**: Modified filtering logic to use pincode instead of GPS distance calculations

### Frontend Features:
1. **Pincode-based Search**: Users can search for food by entering their pincode
2. **Donor Type Filtering**: Filter listings by donor category
3. **Beautiful UI**: Modern, responsive design with Tailwind CSS
4. **Animated Login**: Engaging authentication page with blob animations
5. **Role-based Dashboards**: Separate interfaces for donors and needies

## User Roles

1. **Restaurant/Donor**: Can create food listings, manage donations
2. **Donator/Needy**: Can browse and claim available food listings
3. **NGO**: Same as needy, can claim food for distribution

## Subscription Model

- **Corporate Canteens**: Subscription-based
- **Corporate Restaurants**: Subscription-based
- **Poultries (Animal Waste)**: Subscription-based
- **Small Functions/Events**: Direct donation (no subscription)

## API Endpoints

### Authentication
- `POST /api/register/` - Register new user
- `POST /api/token/` - Login and get JWT token
- `POST /api/token/refresh/` - Refresh JWT token
- `GET /api/profile/` - Get user profile
- `PATCH /api/profile/` - Update user profile

### Listings
- `POST /api/listings/create/` - Create food listing (donors only)
- `GET /api/listings/` - Get all available listings (with filters)
- `GET /api/listings/my-listings/` - Get my listings (donors only)

### Orders
- `POST /api/orders/create/` - Create order (claim food)
- `GET /api/orders/my-orders/` - Get my orders
- `POST /api/orders/{id}/payment/` - Update payment status

### Donations
- `POST /api/donations/create/` - Create donation record
- `GET /api/donations/my-donations/` - Get my donations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support, email support@mealbridge.com or create an issue in the repository.

## Future Enhancements

- Mobile app (React Native)
- Real-time notifications
- Advanced analytics dashboard
- Multi-language support
- Integration with more payment gateways
- Automated matching algorithm
- Impact reporting and certificates
