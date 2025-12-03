# 🏥 CariEmbra - Care Provider Platform

## 📋 Project Overview
CariEmbra is a complete web-based platform connecting care seekers with professional care providers. The platform allows users to find, book, and review care services while providing providers with tools to manage their profiles and appointments.

## 🚀 Live Demo
**Access the website:** `http://localhost:8080/cariembra/`

### Test Credentials:
| Role | Email | Password |
|------|-------|----------|
| Customer | `customer@cariembra.com` | `password123` |
| Provider | `provider@cariembra.com` | `password123` |
| Admin | `admin@cariembra.com` | `password123` |

## 🛠️ Technology Stack
- **Frontend:** HTML5, CSS3, JavaScript
- **Backend:** PHP 7+
- **Database:** MySQL (via XAMPP)
- **Server:** Apache (via XAMPP)
- **Tools:** VS Code, Git, Chrome DevTools

## 📁 Project Structure
```
cariembra/
├── cariembra.html          # Main website interface
├── process.php             # Backend API & form processor
├── database.php            # Database connection test
├── setup.php              # Database installation wizard
├── check-providers.php    # Database debugging tool
├── presentation.html      # Project presentation slides
├── test-tables.html       # Database testing interface
└── DB LAB PROJECT CARIEMBRA.sql  # Complete database schema
```

## ⚡ Quick Start Guide

### 1. Prerequisites
- Install [XAMPP](https://www.apachefriends.org/)
- Enable Apache & MySQL in XAMPP Control Panel
- Modern web browser (Chrome, Firefox, Edge)

### 2. Installation Steps
1. **Start XAMPP:**
   - Open XAMPP Control Panel
   - Click "Start" for **Apache** and **MySQL** (both should turn green)

2. **Place files:**
   - Copy all project files to: `C:\xampp\htdocs\cariembra\`

3. **Setup database:**
   - Open browser, go to: `http://localhost:8080/cariembra/setup.php`
   - Follow the setup instructions (takes 30 seconds)
   - You'll see "✅ SETUP COMPLETE!" message

4. **Launch website:**
   - Go to: `http://localhost:8080/cariembra/cariembra.html`
   - The website is now fully functional!

## 🌟 Key Features

### For Care Seekers:
- 🔍 **Search Providers** - Filter by service type, location, rating
- 👤 **User Registration** - Create account in 30 seconds
- 📅 **Booking System** - Schedule appointments online
- ⭐ **Review & Rating** - Rate providers after service
- 📱 **Mobile Responsive** - Works on all devices

### For Care Providers:
- 🏢 **Profile Management** - Create professional profiles
- 💼 **Service Listings** - List available services with pricing
- 📊 **Dashboard** - View bookings and earnings
- 🏅 **Verification** - Get verified provider badge
- ⏰ **Availability** - Set working hours

### Platform Features:
- 🔒 **Secure Authentication** - Password hashing & sessions
- 📊 **Admin Panel** - Manage users and providers
- 💬 **Notifications** - Real-time alerts for bookings
- 📈 **Analytics** - View platform statistics
- 🛡️ **Security** - Protected against common attacks

## 🗄️ Database Schema
The database includes **20+ tables** with complete relationships:

**Core Tables:**
- `users` - All platform users (customers, providers, admins)
- `service_providers` - Provider business profiles
- `bookings` - Appointment scheduling
- `reviews` - Customer ratings and feedback
- `service_categories` - Available care services

**Advanced Features:**
- ✅ Stored procedures for rating calculations
- ✅ Triggers for automatic updates
- ✅ Views for reporting
- ✅ Full referential integrity

## 👥 Team Contributions

### Member A - Backend & Database Specialist
- Designed complete database schema (20+ tables)
- Implemented PHP backend API with RESTful endpoints
- Created secure authentication system
- Developed stored procedures and triggers
- Implemented search functionality
- Set up database security measures

### Member B - Frontend & UI/UX Specialist
- Designed responsive user interface
- Implemented JavaScript functionality
- Created interactive forms with validation
- Developed mobile-responsive design
- Built presentation website
- Added animations and transitions

## 🧪 Testing the Platform

### Quick Tests:
1. **Homepage:** `http://localhost:8080/cariembra/cariembra.html`
2. **Database Status:** `http://localhost:8080/cariembra/database.php`
3. **API Test:** `http://localhost:8080/cariembra/process.php`
4. **Presentation:** `http://localhost:8080/cariembra/presentation.html`

### Test Scenarios:
```plaintext
1. Register as new customer
2. Login with test credentials
3. Search for "elderly care"
4. Book a provider
5. Check database for new booking
6. View provider ratings
```

## 🔧 Troubleshooting

| Issue | Solution |
|-------|----------|
| **Website not loading** | Check XAMPP is running (Apache green) |
| **Database error** | Check MySQL is running (MySQL green) |
| **Port 8080 not working** | Try `http://localhost/cariembra/` |
| **No providers showing** | Run `check-providers.php` |
| **Login not working** | Use test credentials above |

## 📊 Project Statistics
- ✅ **100% Functional** - All features working
- ⏱️ **Development Time** - 50+ hours
- 🗃️ **Database Tables** - 20+ with relationships
- 👥 **Team Members** - 2 developers
- 📱 **Device Support** - Mobile, tablet, desktop
- 🔒 **Security Features** - Password hashing, SQL injection protection

## 📚 Learning Outcomes
- Full-stack web development
- Database design and management
- Team collaboration and project management
- Problem-solving and debugging
- User experience design
- Security implementation

## 🔮 Future Enhancements
1. **Payment Gateway** - Integrate Stripe/PayPal
2. **Mobile App** - iOS and Android versions
3. **Real-time Chat** - Provider-customer messaging
4. **Video Consultations** - Integrated video calls
5. **AI Matching** - Smart provider recommendations
6. **Multi-language** - Support for multiple languages

## 📄 License
This project is created for educational purposes as part of a database lab project.

## 🙏 Acknowledgments
- **Instructor** - For guidance and support
- **XAMPP** - For the development environment
- **Open Source Community** - For tools and resources

---
**🎯 Ready to Present:** Open `presentation.html` for a complete slideshow presentation of this project.

**🚀 Project Status:** **COMPLETE & READY FOR DEMONSTRATION**

---

## 💡 Quick Commands for Presentation Day
```bash
# Start XAMPP (Before presentation)
1. Open XAMPP Control Panel
2. Click START for Apache
3. Click START for MySQL

# Test URLs (During presentation)
1. Main Website: http://localhost:8080/cariembra/cariembra.html
2. Database: http://localhost:8080/cariembra/database.php
3. Presentation: http://localhost:8080/cariembra/presentation.html

# Demo Flow (5 minutes)
1. Show homepage with providers
2. Register new user
3. Login with test account
4. Search for services
5. Book a provider
6. Show database structure
```

**✨ Project developed by Marjan Yousafzai**
