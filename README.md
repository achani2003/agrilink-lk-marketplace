# AgriLink LK – Online Agriculture Marketplace

## Project Description

**AgriLink LK** is a web-based online agricultural marketplace designed to connect farmers and buyers directly.

The platform helps farmers advertise and sell their agricultural products while allowing buyers to browse fresh products, add products to a shopping cart, place orders, make payments, and track their deliveries.

The system also includes administrative, agricultural inspection, and delivery-management functions. These functions help manage products, users, orders, payments, product quality, deliveries, notifications, reviews, and reports through one centralized platform.

The main purpose of AgriLink LK is to reduce the communication gap between farmers and buyers, improve farmers’ access to the market, and make purchasing agricultural products easier and more convenient.

## Main Features

* User registration and secure login
* Password recovery and password reset
* Role-based dashboards
* Product and category management
* Product image uploading
* Online agricultural marketplace
* Product search and product details
* Shopping cart management
* Checkout and order placement
* Order tracking and order management
* Payment management
* Delivery assignment and tracking
* Product quality inspections
* Customer reviews and ratings
* User notifications
* Farmer stock management
* Low-stock identification
* Administrative reports
* AI-based agricultural and business insights
* Profile management
* Authentication and authorization

## User Roles

The system contains five main user roles:

1. Buyer
2. Farmer
3. Administrator
4. Agricultural Officer
5. Delivery Officer

## Buyer Functions

Buyers can:

* Register and log in
* View the buyer dashboard
* Browse agricultural products
* Search and filter products
* View product details
* Add products to the shopping cart
* Update or remove cart items
* Proceed to checkout
* Place orders
* View order history
* View order details
* Track order progress
* Add product reviews and ratings
* View notifications
* Manage their profile

## Farmer Functions

Farmers can:

* Register and log in
* View the farmer dashboard
* Add new agricultural products
* Upload product images
* Edit product information
* Delete products
* Manage product prices and quantities
* View available stock
* Identify low-stock products
* View customer orders
* View order details
* Manage deliveries
* View payment information
* Read customer reviews
* View notifications
* Access AI-based insights
* Manage their profile

## Administrator Functions

Administrators can:

* Log in to the administrator dashboard
* Manage farmers
* Manage buyers
* Add and manage agricultural officers
* Add and manage delivery officers
* Manage agricultural products
* Manage product categories
* Manage customer orders
* Manage payments
* Manage deliveries
* View customer reviews
* Send and manage notifications
* View system reports
* Access the AI dashboard
* Manage system settings

## Agricultural Officer Functions

Agricultural officers can:

* Log in to the officer dashboard
* View registered farmers
* View farmer details
* View agricultural products
* View product details
* Perform product quality inspections
* Add inspection results
* Monitor market prices
* View notifications
* Manage their profile

## Delivery Officer Functions

Delivery officers can:

* Log in to the delivery dashboard
* View assigned deliveries
* View delivery details
* Update delivery progress
* Mark an order as picked up
* Mark an order as out for delivery
* Mark an order as delivered
* Manage their profile

## Order Process

The basic order process is:

```text
Buyer browses products
        ↓
Buyer views product details
        ↓
Buyer adds products to the cart
        ↓
Buyer proceeds to checkout
        ↓
Buyer places the order
        ↓
The order is saved in the database
        ↓
Farmer and administrator manage the order
        ↓
A delivery officer is assigned
        ↓
The delivery status is updated
        ↓
Buyer receives the order
        ↓
Buyer can submit a review
```

## Technologies Used

### Backend

* Java
* Java Servlets
* JavaServer Pages – JSP
* JDBC
* DAO pattern
* Java service classes

### Frontend

* HTML5
* CSS3
* JavaScript
* Bootstrap
* JSP and JSTL

### Database

* MySQL
* JDBC database connection

### Development Tools

* NetBeans IDE
* Apache Ant
* Apache Tomcat or a compatible Java web server
* Git
* GitHub

## System Architecture

The project follows the **Model–View–Controller architecture**.

### Model

Model classes represent the main data objects of the system, including:

* User
* Farmer
* Buyer
* Product
* Product Image
* Category
* Cart
* Cart Item
* Order
* Order Item
* Payment
* Delivery
* Review
* Notification
* AI Insight

### View

JSP pages provide the user interfaces for:

* Buyers
* Farmers
* Administrators
* Agricultural officers
* Delivery officers

### Controller

Java Servlets receive user requests, communicate with service and DAO classes, and redirect or forward users to the correct JSP pages.

### DAO

DAO classes communicate with the database and perform operations such as:

* Insert
* Select
* Update
* Delete

### Service Layer

Service classes contain business logic related to:

* Authentication
* Orders
* Payments
* Deliveries
* Notifications
* Reports
* AI insights

## Project Structure

```text
agrilink-lk-marketplace/
│
├── src/
│   └── java/com/agrilink/
│       ├── controller/
│       ├── dao/
│       ├── filter/
│       ├── model/
│       ├── service/
│       └── util/
│
├── web/
│   ├── admin/
│   ├── buyer/
│   ├── farmer/
│   ├── officer/
│   ├── delivery/
│   ├── includes/
│   ├── assets/
│   └── WEB-INF/
│
├── nbproject/
├── build.xml
└── README.md
```

## Security

The application uses:

* Session-based authentication
* Role-based authorization
* Authentication filters
* Authorization filters
* Password validation
* Input validation
* Protected dashboards
* Role-based page access

## Requirements

Before running the project, install:

* Java Development Kit
* NetBeans IDE
* Apache Tomcat or another compatible Java web server
* MySQL Server
* MySQL JDBC Driver

## How to Run the Project

1. Clone the repository:

```bash
git clone https://github.com/achani2003/agrilink-lk-marketplace.git
```

2. Open NetBeans IDE.

3. Select **File → Open Project**.

4. Select the cloned `agrilink-lk-marketplace` folder.

5. Create the required MySQL database.

6. Import the project database tables.

7. Configure the database connection in:

```text
src/java/com/agrilink/util/DBConnection.java
```

8. Add the required MySQL JDBC driver and other project libraries.

9. Configure Apache Tomcat or another compatible Java web server.

10. Clean and build the project.

11. Run the project from NetBeans.

## Project Objectives

The main objectives of AgriLink LK are:

* Connect farmers directly with buyers
* Help farmers reach a wider market
* Allow buyers to purchase fresh agricultural products
* Reduce unnecessary intermediaries
* Support product and stock management
* Improve order and delivery coordination
* Support agricultural product quality inspections
* Provide useful reports and business insights
* Create a centralized digital agricultural marketplace

## Future Improvements

Possible future improvements include:

* Online payment-gateway integration
* Real-time delivery tracking
* Mobile application support
* SMS and email notifications
* Sinhala and Tamil language support
* Live chat between farmers and buyers
* Advanced AI product recommendations
* Crop demand forecasting
* Weather information integration
* Location-based product searching
* Farmer verification
* Automatic invoice generation

## Conclusion

AgriLink LK provides a centralized platform for managing agricultural product sales, purchases, payments, quality inspections, and deliveries.

It supports farmers, buyers, administrators, agricultural officers, and delivery officers through separate role-based dashboards. The system aims to improve agricultural trading by making it more direct, organized, transparent, and convenient.
