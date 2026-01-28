# Delivery Route Optimizer Mobile App 🚚📱

A Flutter-based mobile application that optimizes delivery routes using a Smart Python Backend and OSRM (Open Source Routing Machine). It helps couriers find the most efficient path to deliver packages in Tampere, Finland.

![Optimized Route Demo](screenshots/demo_route.png)

## 🚀 Features

*   **Interactive Map**: Full-screen map powered by `flutter_map` and OpenStreetMap.
*   **Smart Routing**: Fetches the optimized stop order from a custom Python backend utilizing a Nearest Neighbor algorithm.
*   **Real Road Geometry**: Visualizes the actual driving path using OSRM, ensuring realistic route visualization (not just straight lines).
*   **Material Design 3**: Modern and clean UI.

## 🛠️ Architecture

This project consists of two main parts:

1.  **Mobile App (Flutter)**: This repository. Handles the UI, map visualization, and user interaction.
2.  **Backend API (Python/Flask)**: Handles the heavy lifting of route optimization algorithms.

> **Note**: The backend code is located in a separate repository/directory (`delivery-route-optimizer`).

## ⚙️ Setup & Installation

### 1. Prerequisites
*   Flutter SDK installed.
*   Python 3.x installed (for the backend).

### 2. Run the Backend (Required)
The app needs the local Python API to be running to calculate routes.

```bash
cd path/to/delivery-route-optimizer
pip install -r requirements.txt
python3 api.py
```
*Ensure the server is running on port `5001`.*

### 3. Run the Mobile App
Clone this repository and run the app:

```bash
git clone https://github.com/kapucuonur/delivery_mobile_app.git
cd delivery_mobile_app
flutter pub get
flutter run
```

## 📍 usage
1.  Launch the app.
2.  You will see the depot (Black marker) and delivery stops (Red markers).
3.  Press the **Route Button** (Floating Action Button).
4.  The app will communicate with the Python backend to get the optimal order, then fetch the driving path from OSRM, and display the optimized route on the map.

## 📄 License
MIT License
