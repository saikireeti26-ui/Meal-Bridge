# Meal Bridge - System Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         MEAL BRIDGE                              │
│                  Food Waste Management Platform                  │
└─────────────────────────────────────────────────────────────────┘

┌──────────────────────┐              ┌──────────────────────┐
│   FRONTEND (React)   │◄────────────►│  BACKEND (Django)    │
│   Port: 5173         │   REST API   │  Port: 8000          │
└──────────────────────┘              └──────────────────────┘
```

## User Flow Diagram

### Donor Flow (Restaurant/Canteen)
```
┌─────────────┐
│   Register  │
│  (Donor)    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Login     │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────┐
│   Donor Dashboard           │
│  ┌───────────────────────┐  │
│  │ Create Food Listing   │  │
│  │ - Title               │  │
│  │ - Food Type           │  │
│  │ - Quantity (kg)       │  │
│  │ - Price               │  │
│  │ - Pincode             │  │
│  │ - Donor Type          │  │
│  │ - Expiry & Pickup     │  │
│  └───────────────────────┘  │
│                             │
│  ┌───────────────────────┐  │
│  │ View My Listings      │  │
│  │ - Available           │  │
│  │ - Claimed             │  │
│  │ - Donated             │  │
│  └───────────────────────┘  │
└─────────────────────────────┘
```

### Needy/NGO Flow
```
┌─────────────┐
│   Register  │
│ (Needy/NGO) │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   Login     │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────┐
│   Needy Dashboard           │
│  ┌───────────────────────┐  │
│  │ Search Food           │  │
│  │ Filters:              │  │
│  │ - Pincode             │  │
│  │ - Donor Type          │  │
│  │ - Food Type           │  │
│  └───────────────────────┘  │
│           │                 │
│           ▼                 │
│  ┌───────────────────────┐  │
│  │ Available Listings    │  │
│  │ - View Details        │  │
│  │ - Claim Food          │  │
│  └───────────────────────┘  │
│           │                 │
│           ▼                 │
│  ┌───────────────────────┐  │
│  │ My Orders             │  │
│  │ - Payment Status      │  │
│  │ - Collection Details  │  │
│  └───────────────────────┘  │
└─────────────────────────────┘
```

## Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         FRONTEND LAYER                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │  AuthPage    │  │  Dashboard   │  │  Components  │          │
│  │  - Login     │  │  - Donor     │  │  - Donor     │          │
│  │  - Register  │  │  - Needy     │  │  - Needy     │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                 │                   │
│         └─────────────────┴─────────────────┘                   │
│                           │                                      │
│                  ┌────────▼────────┐                            │
│                  │  AuthContext    │                            │
│                  │  - User State   │                            │
│                  │  - Auth Methods │                            │
│                  └────────┬────────┘                            │
│                           │                                      │
│                  ┌────────▼────────┐                            │
│                  │   API Service   │                            │
│                  │  - Axios        │                            │
│                  │  - Interceptors │                            │
│                  └────────┬────────┘                            │
└───────────────────────────┼─────────────────────────────────────┘
                            │
                    HTTP/REST API
                            │
┌───────────────────────────▼─────────────────────────────────────┐
│                         BACKEND LAYER                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    Django REST Framework                  │   │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐         │   │
│  │  │   Views    │  │Serializers │  │   Models   │         │   │
│  │  └────────────┘  └────────────┘  └────────────┘         │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │  Core App    │  │ Listings App │  │  Orders App  │          │
│  │  - User      │  │ - FoodListing│  │  - Order     │          │
│  │  - Auth      │  │ - Pincode    │  │  - Payment   │          │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘          │
│         │                 │                 │                   │
│         └─────────────────┴─────────────────┘                   │
│                           │                                      │
│                  ┌────────▼────────┐                            │
│                  │   Database      │                            │
│                  │   (SQLite/      │                            │
│                  │   PostgreSQL)   │                            │
│                  └─────────────────┘                            │
└─────────────────────────────────────────────────────────────────┘
```

## Database Schema

```
┌─────────────────────┐
│       User          │
├─────────────────────┤
│ id (PK)             │
│ username            │
│ email               │
│ password            │
│ role                │◄──────┐
│ phone               │       │
│ address             │       │
│ pincode             │       │
│ is_subscription     │       │
└─────────────────────┘       │
                              │
                              │
┌─────────────────────┐       │
│   FoodListing       │       │
├─────────────────────┤       │
│ id (PK)             │       │
│ restaurant (FK)     │───────┘
│ title               │
│ description         │
│ food_type           │
│ quantity_kg         │
│ unit_price          │
│ total_price         │
│ expiry_datetime     │
│ pickup_start        │
│ pickup_end          │
│ status              │
│ pincode             │
│ donor_type          │
│ photos              │
│ created_at          │
│ updated_at          │
└──────┬──────────────┘
       │
       │
       │              ┌─────────────────────┐
       │              │       Order         │
       │              ├─────────────────────┤
       │              │ id (PK)             │
       │              │ donator (FK)        │───────┐
       └──────────────┤ listing (FK)        │       │
                      │ payment_status      │       │
                      │ razorpay_order_id   │       │
                      │ razorpay_payment_id │       │
                      │ collection_datetime │       │
                      │ created_at          │       │
                      └──────┬──────────────┘       │
                             │                      │
                             │                      │
                      ┌──────▼──────────────┐       │
                      │     Donation        │       │
                      ├─────────────────────┤       │
                      │ id (PK)             │       │
                      │ order (FK)          │       │
                      │ donator (FK)        │───────┘
                      │ needy_count         │
                      │ dropoff_datetime    │
                      │ location            │
                      └─────────────────────┘
```

## Pincode-Based Matching System

```
┌─────────────────────────────────────────────────────────────┐
│              PINCODE MATCHING ALGORITHM                      │
└─────────────────────────────────────────────────────────────┘

Needy User (Pincode: 560001)
         │
         ▼
    Search Request
    ┌──────────────┐
    │ pincode=560001│
    │ donor_type=?  │
    │ food_type=?   │
    └───────┬──────┘
            │
            ▼
    ┌───────────────────────────┐
    │  Backend Filter Query     │
    │  FoodListing.objects      │
    │  .filter(                 │
    │    pincode='560001',      │
    │    status='available'     │
    │  )                        │
    └───────┬───────────────────┘
            │
            ▼
    ┌───────────────────────────┐
    │  Matching Listings        │
    │  ┌─────────────────────┐  │
    │  │ Listing 1           │  │
    │  │ Pincode: 560001     │  │
    │  │ Type: Veg           │  │
    │  │ Qty: 10kg           │  │
    │  └─────────────────────┘  │
    │  ┌─────────────────────┐  │
    │  │ Listing 2           │  │
    │  │ Pincode: 560001     │  │
    │  │ Type: Non-Veg       │  │
    │  │ Qty: 5kg            │  │
    │  └─────────────────────┘  │
    └───────────────────────────┘
            │
            ▼
    Display to User
```

## Donor Type Categories

```
┌─────────────────────────────────────────────────────────────┐
│                    DONOR TYPES                               │
└─────────────────────────────────────────────────────────────┘

┌──────────────────────┐
│  SUBSCRIPTION-BASED  │
├──────────────────────┤
│                      │
│  ┌────────────────┐  │
│  │ Corporate      │  │
│  │ Canteen        │  │
│  │ - Daily food   │  │
│  │ - Regular      │  │
│  └────────────────┘  │
│                      │
│  ┌────────────────┐  │
│  │ Corporate      │  │
│  │ Restaurant     │  │
│  │ - Surplus      │  │
│  │ - Regular      │  │
│  └────────────────┘  │
│                      │
│  ┌────────────────┐  │
│  │ Poultry/       │  │
│  │ Animal Waste   │  │
│  │ - Feed waste   │  │
│  │ - Regular      │  │
│  └────────────────┘  │
└──────────────────────┘

┌──────────────────────┐
│   DIRECT DONATION    │
├──────────────────────┤
│                      │
│  ┌────────────────┐  │
│  │ Small          │  │
│  │ Functions      │  │
│  │ - One-time     │  │
│  │ - Events       │  │
│  │ - Birthdays    │  │
│  └────────────────┘  │
└──────────────────────┘
```

## Technology Stack

```
┌─────────────────────────────────────────────────────────────┐
│                    FRONTEND STACK                            │
├─────────────────────────────────────────────────────────────┤
│  React 18                                                    │
│  React Router DOM                                            │
│  Axios                                                       │
│  Tailwind CSS                                                │
│  Vite                                                        │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    BACKEND STACK                             │
├─────────────────────────────────────────────────────────────┤
│  Django 5.2                                                  │
│  Django REST Framework                                       │
│  JWT Authentication (Simple JWT)                             │
│  Django CORS Headers                                         │
│  Django Filters                                              │
│  Cloudinary (Image Storage)                                  │
│  Razorpay (Payments)                                         │
│  Celery (Background Tasks)                                   │
│  Redis (Task Queue)                                          │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    DATABASE                                  │
├─────────────────────────────────────────────────────────────┤
│  SQLite (Development)                                        │
│  PostgreSQL (Production - Recommended)                       │
└─────────────────────────────────────────────────────────────┘
```

## Deployment Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    PRODUCTION SETUP                          │
└─────────────────────────────────────────────────────────────┘

┌──────────────────┐
│   Users/Clients  │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│   CDN/Hosting    │
│   (Vercel/       │
│    Netlify)      │
│   - Frontend     │
└────────┬─────────┘
         │
         ▼ API Calls
┌──────────────────┐
│   Load Balancer  │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│   Django App     │
│   (Gunicorn)     │
│   - Backend API  │
└────────┬─────────┘
         │
         ├──────────────┐
         │              │
         ▼              ▼
┌──────────────┐  ┌──────────────┐
│  PostgreSQL  │  │   Redis      │
│  Database    │  │   Cache      │
└──────────────┘  └──────────────┘
         │
         ▼
┌──────────────────┐
│   Cloudinary     │
│   (Media Files)  │
└──────────────────┘
```

This architecture provides a scalable, maintainable, and efficient food waste management platform!
