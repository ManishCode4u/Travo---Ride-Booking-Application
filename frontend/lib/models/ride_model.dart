class RideModel {
  final String id;
  final String type; // Bike, Auto, Car
  final String status; // Completed, Cancelled
  final String date;
  final String pickupLocation;
  final String dropLocation;
  final double fare;
  final String paymentMethod; // Cash, Wallet, UPI

  // Details specific info
  final String driverName;
  final String vehicleNumber;
  final String duration;
  final double distanceKm;

  RideModel({
    required this.id,
    required this.type,
    required this.status,
    required this.date,
    required this.pickupLocation,
    required this.dropLocation,
    required this.fare,
    required this.paymentMethod,
    required this.driverName,
    required this.vehicleNumber,
    required this.duration,
    required this.distanceKm,
  });
}

// Mock Data List
final List<RideModel> mockRides = [
  RideModel(
    id: "TRV-9824X",
    type: "Bike",
    status: "Completed",
    date: "12 March 2026, 14:30",
    pickupLocation: "Sector 62, Noida",
    dropLocation: "Indirapuram, Ghaziabad",
    fare: 92.0,
    paymentMethod: "UPI",
    driverName: "Rahul Sharma",
    vehicleNumber: "UP 16 AB 1234",
    duration: "24 mins",
    distanceKm: 4.2,
  ),
  RideModel(
    id: "TRV-8371B",
    type: "Auto",
    status: "Cancelled",
    date: "10 March 2026, 09:15",
    pickupLocation: "DLF Cyber City, Gurugram",
    dropLocation: "Huda City Centre Metro",
    fare: 155.0,
    paymentMethod: "Cash",
    driverName: "Amit Singh",
    vehicleNumber: "HR 26 XX 8901",
    duration: "18 mins",
    distanceKm: 6.8,
  ),
  RideModel(
    id: "TRV-1102P",
    type: "Car",
    status: "Completed",
    date: "05 March 2026, 18:45",
    pickupLocation: "Connaught Place, Delhi",
    dropLocation: "Vasant Kunj, Delhi",
    fare: 420.0,
    paymentMethod: "Wallet",
    driverName: "Vikram Verma",
    vehicleNumber: "DL 1Z CD 5678",
    duration: "45 mins",
    distanceKm: 14.5,
  ),
  RideModel(
    id: "TRV-5544K",
    type: "Bike",
    status: "Completed",
    date: "01 March 2026, 11:20",
    pickupLocation: "Noida Sector 15 Metro",
    dropLocation: "Film City, Noida",
    fare: 45.0,
    paymentMethod: "Cash",
    driverName: "Suresh Kumar",
    vehicleNumber: "UP 16 YY 9988",
    duration: "12 mins",
    distanceKm: 2.1,
  ),
  RideModel(
    id: "TRV-2938C",
    type: "Auto",
    status: "Cancelled",
    date: "28 Feb 2026, 21:10",
    pickupLocation: "Saket Metro Station",
    dropLocation: "Malviya Nagar",
    fare: 80.0,
    paymentMethod: "UPI",
    driverName: "Rajeev Das",
    vehicleNumber: "DL 3S EF 1122",
    duration: "15 mins",
    distanceKm: 3.5,
  ),
  RideModel(
    id: "TRV-7766M",
    type: "Car",
    status: "Completed",
    date: "20 Feb 2026, 15:00",
    pickupLocation: "IGI Airport T3",
    dropLocation: "Dwarka Sector 10",
    fare: 350.0,
    paymentMethod: "Wallet",
    driverName: "Manish Yadav",
    vehicleNumber: "DL 1R TX 4433",
    duration: "30 mins",
    distanceKm: 12.0,
  ),
];
