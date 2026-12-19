class ActivityModel {
  final String id;
  final String type; // Ride, Delivery
  final String subType; // Bike, Auto, Car, Parcel
  final String status; // Completed, Cancelled
  final String date;
  final String pickupLocation;
  final String dropLocation;
  final double amount;
  final String paymentMethod; // Cash, Wallet, UPI

  // Additional Details
  final String personName; // Driver or Delivery Partner Name
  final String vehicleNumber;
  final String duration;
  final double distanceKm;

  ActivityModel({
    required this.id,
    required this.type,
    required this.subType,
    required this.status,
    required this.date,
    required this.pickupLocation,
    required this.dropLocation,
    required this.amount,
    required this.paymentMethod,
    required this.personName,
    required this.vehicleNumber,
    required this.duration,
    required this.distanceKm,
  });
}

// Mock Activity Data List
final List<ActivityModel> mockActivities = [
  ActivityModel(
    id: "ACT-RD-9824X",
    type: "Ride",
    subType: "Bike",
    status: "Completed",
    date: "12 March 2026, 14:30",
    pickupLocation: "Sector 62, Noida",
    dropLocation: "Indirapuram, Ghaziabad",
    amount: 92.0,
    paymentMethod: "UPI",
    personName: "Rahul Sharma",
    vehicleNumber: "UP 16 AB 1234",
    duration: "24 mins",
    distanceKm: 4.2,
  ),
  ActivityModel(
    id: "ACT-DL-4451M",
    type: "Delivery",
    subType: "Parcel",
    status: "Completed",
    date: "11 March 2026, 10:15",
    pickupLocation: "Connaught Place, Delhi",
    dropLocation: "Karol Bagh, Delhi",
    amount: 65.0,
    paymentMethod: "Wallet",
    personName: "Amit Singh",
    vehicleNumber: "DL 1Z CD 5678",
    duration: "30 mins",
    distanceKm: 6.5,
  ),
  ActivityModel(
    id: "ACT-RD-8371B",
    type: "Ride",
    subType: "Auto",
    status: "Cancelled",
    date: "10 March 2026, 09:15",
    pickupLocation: "DLF Cyber City, Gurugram",
    dropLocation: "Huda City Centre Metro",
    amount: 155.0,
    paymentMethod: "Cash",
    personName: "Vikram Verma",
    vehicleNumber: "HR 26 XX 8901",
    duration: "18 mins",
    distanceKm: 6.8,
  ),
  ActivityModel(
    id: "ACT-DL-2938C",
    type: "Delivery",
    subType: "Parcel",
    status: "Cancelled",
    date: "08 March 2026, 16:40",
    pickupLocation: "Saket Metro Station",
    dropLocation: "Malviya Nagar",
    amount: 40.0,
    paymentMethod: "UPI",
    personName: "Rajeev Das",
    vehicleNumber: "DL 3S EF 1122",
    duration: "15 mins",
    distanceKm: 3.5,
  ),
  ActivityModel(
    id: "ACT-RD-1102P",
    type: "Ride",
    subType: "Car",
    status: "Completed",
    date: "05 March 2026, 18:45",
    pickupLocation: "IGI Airport T3",
    dropLocation: "Dwarka Sector 10",
    amount: 350.0,
    paymentMethod: "Wallet",
    personName: "Manish Yadav",
    vehicleNumber: "DL 1R TX 4433",
    duration: "45 mins",
    distanceKm: 12.0,
  ),
];
