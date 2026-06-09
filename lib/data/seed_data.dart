import 'package:flutter/material.dart';

import '../models/category_item.dart';
import '../models/listing.dart';

const categories = [
  CategoryItem('Vehicles', Icons.directions_car_rounded, Color(0xFF006B3F)),
  CategoryItem('Property', Icons.apartment_rounded, Color(0xFF0D8B58)),
  CategoryItem('Electronics', Icons.phone_iphone_rounded, Color(0xFF005534)),
  CategoryItem('Fashion', Icons.checkroom_rounded, Color(0xFF789B35)),
  CategoryItem('Home', Icons.chair_rounded, Color(0xFF006B3F)),
  CategoryItem('Jobs', Icons.work_rounded, Color(0xFF0D8B58)),
  CategoryItem('Services', Icons.handyman_rounded, Color(0xFF789B35)),
  CategoryItem('More', Icons.grid_view_rounded, Color(0xFF55786A)),
];

const seedListings = [
  Listing(
    id: 'phone-1',
    title: 'iPhone 13 Pro Max',
    category: 'Electronics',
    price: '\$650',
    location: 'Juba, South Sudan',
    imageUrl:
        'https://images.unsplash.com/photo-1632633173522-47456de71b90?auto=format&fit=crop&w=800&q=80',
    sellerName: 'James Deng',
    sellerPhone: '+211 912 000 120',
    sellerEmail: 'james@sukjuba.com',
    sellerCity: 'Juba',
    time: '2 hours ago',
    description:
        '256GB iPhone 13 Pro Max in excellent condition. Battery health 90%, no scratches, charger included.',
  ),
  Listing(
    id: 'car-1',
    title: 'Toyota Camry 2015',
    category: 'Vehicles',
    price: '\$8,500',
    location: 'Munuki, Juba',
    imageUrl:
        'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Michael John',
    sellerPhone: '+211 923 440 012',
    sellerEmail: 'michael@sukjuba.com',
    sellerCity: 'Munuki',
    time: 'Today',
    description:
        'Clean Toyota Camry, automatic transmission, air conditioning, recently serviced and ready to drive.',
  ),
  Listing(
    id: 'home-2',
    title: '2 Bedroom Apartment',
    category: 'Property',
    price: '\$350/month',
    location: 'Thongpiny, Juba',
    imageUrl:
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Nyamal Homes',
    sellerPhone: '+211 922 883 990',
    sellerEmail: 'homes@sukjuba.com',
    sellerCity: 'Thongpiny',
    time: 'Yesterday',
    description:
        'Secure two bedroom apartment close to shops and transport. Water tank and standby generator available.',
  ),
  Listing(
    id: 'phone-2',
    title: 'Samsung Galaxy A24',
    category: 'Electronics',
    price: '\$180',
    location: 'Konyo Konyo Market',
    imageUrl:
        'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Ajak Store',
    sellerPhone: '+211 911 733 400',
    sellerEmail: 'ajak@sukjuba.com',
    sellerCity: 'Konyo Konyo',
    time: '3 hours ago',
    description:
        'Original Samsung Galaxy A24, dual SIM, boxed with receipt. Seller can deliver within Juba.',
  ),
  Listing(
    id: 'fashion-1',
    title: 'Ladies Ankara Dress',
    category: 'Fashion',
    price: '\$45',
    location: 'Juba Town',
    imageUrl:
        'https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Lulu Fashion',
    sellerPhone: '+211 920 808 555',
    sellerEmail: 'lulu@sukjuba.com',
    sellerCity: 'Juba Town',
    time: 'Today',
    description:
        'Handmade Ankara dress, available in different sizes. Custom orders accepted.',
  ),
  Listing(
    id: 'home-1',
    title: 'Modern Sofa Set',
    category: 'Home',
    price: '\$280',
    location: 'Gudele, Juba',
    imageUrl:
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Home Touch Juba',
    sellerPhone: '+211 918 222 901',
    sellerEmail: 'home@sukjuba.com',
    sellerCity: 'Juba',
    time: 'Today',
    description:
        'Comfortable five seat sofa set, clean fabric, ready for pickup or delivery in Juba.',
    details: {
      'Type': 'Furniture',
      'Rooms': 'Living room',
      'Amenities': 'Delivery available',
    },
  ),
  Listing(
    id: 'job-1',
    title: 'Restaurant Cashier',
    category: 'Jobs',
    price: '\$450/month',
    location: 'Juba Town',
    imageUrl:
        'https://images.unsplash.com/photo-1556740758-90de374c12ad?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Nile Cafe',
    sellerPhone: '+211 917 440 220',
    sellerEmail: 'jobs@sukjuba.com',
    sellerCity: 'Juba',
    time: 'Today',
    description:
        'Cashier needed for a busy restaurant. Experience with customer service is preferred.',
    details: {
      'Company': 'Nile Cafe',
      'Job Type': 'Full-time',
      'Salary Period': 'Monthly',
    },
  ),
  Listing(
    id: 'service-1',
    title: 'Phone Repair Service',
    category: 'Services',
    price: '15000 SSP',
    location: 'Konyo Konyo, Juba',
    imageUrl:
        'https://images.unsplash.com/photo-1581092160607-ee22621dd758?auto=format&fit=crop&w=800&q=80',
    sellerName: 'Ajak Repairs',
    sellerPhone: '+211 911 733 400',
    sellerEmail: 'repair@sukjuba.com',
    sellerCity: 'Juba',
    time: '1 hour ago',
    description:
        'Screen replacement, charging port repair, battery replacement, and diagnostics.',
    details: {
      'Service Type': 'Phone repair',
      'Availability': 'Every day',
      'Service Area': 'Juba',
    },
  ),
];
