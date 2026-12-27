# LifeSaver Blood Donor Finder

A Flutter app that connects patients who need blood with nearby donors. Patients can search donors by blood group and city, send a request, and get notified when a donor accepts. Donors can set their availability and accept or decline requests. An admin panel manages donors and requests.

## Features

- Register and login as a patient or donor
- Search donors by blood group and city
- Send blood requests, including emergency requests
- Patient can call the donor after the request is accepted
- Donors can accept or decline requests
- Donor availability on/off
- Admin dashboard with total donors, available donors and requests
- Admin can manage and remove donors
- All patient, donor and request data is saved in an SQLite database
- New users and donors are saved in the database automatically when they register

## Screenshots

### Register and Login

<img src="Screenshots/register.jpeg" width="220"> <img src="Screenshots/login.jpeg" width="220">

### Patient

<img src="Screenshots/patient_account.jpeg" width="220"> <img src="Screenshots/patient_account_search_donor.jpeg" width="220"> <img src="Screenshots/patient_send_request.jpeg" width="220"> <img src="Screenshots/patient_account_my_request.jpeg" width="220">

### Donor

<img src="Screenshots/donor_account.jpeg" width="220">

### Admin

<img src="Screenshots/admin_account.jpeg" width="220"> <img src="Screenshots/admin_manage_donor.jpeg" width="220">

## Built With

- Flutter
- Dart
- SQLite (sqflite)

## How to Run

- flutter pub get
- flutter run