import 'package:flutter/material.dart';
import '../models/nearby_category.dart';

const List<NearbyCategory> nearbyCategories = [

  NearbyCategory(
    title: "Hospitals",
    icon: Icons.local_hospital,
    placeType: "hospital",
  ),

  NearbyCategory(
    title: "Police Stations",
    icon: Icons.local_police,
    placeType: "police",
  ),

  NearbyCategory(
    title: "Pharmacies",
    icon: Icons.local_pharmacy,
    placeType: "pharmacy",
  ),

  NearbyCategory(
    title: "Restaurants",
    icon: Icons.restaurant,
    placeType: "restaurant",
  ),

  NearbyCategory(
    title: "Hotels",
    icon: Icons.hotel,
    placeType: "lodging",
  ),

  NearbyCategory(
    title: "Petrol Pumps",
    icon: Icons.local_gas_station,
    placeType: "gas_station",
  ),

  NearbyCategory(
    title: "Parking",
    icon: Icons.local_parking,
    placeType: "parking",
  ),

  NearbyCategory(
    title: "ATMs",
    icon: Icons.atm,
    placeType: "atm",
  ),

  NearbyCategory(
    title: "Bus Stops",
    icon: Icons.directions_bus,
    placeType: "bus_station",
  ),

  NearbyCategory(
    title: "Railway Stations",
    icon: Icons.train,
    placeType: "train_station",
  ),

  NearbyCategory(
    title: "Banks",
    icon: Icons.account_balance,
    placeType: "bank",
  ),

  NearbyCategory(
    title: "Tourist Places",
    icon: Icons.place,
    placeType: "tourist_attraction",
  ),
];