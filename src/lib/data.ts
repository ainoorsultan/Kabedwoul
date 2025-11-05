import type { Order, Transaction } from './types';

export const scrapCategories = ['Metal', 'Plastic', 'Paper', 'E-Waste', 'Glass', 'Cardboard', 'Mixed'];

export const mockOrders: Order[] = [
  {
    id: 'ORD-001',
    date: '2023-10-26',
    category: 'Metal',
    weight: 15.5,
    price: 465,
    status: 'Paid',
  },
  {
    id: 'ORD-002',
    date: '2023-10-24',
    category: 'Cardboard',
    weight: 30,
    price: 300,
    status: 'Picked',
  },
  {
    id: 'ORD-003',
    date: '2023-10-22',
    category: 'Plastic',
    weight: 12.2,
    price: 183,
    status: 'Paid',
  },
  {
    id: 'ORD-004',
    date: '2023-10-21',
    category: 'E-Waste',
    weight: 5,
    price: 250,
    status: 'Paid',
  },
    {
    id: 'ORD-005',
    date: '2023-10-28',
    category: 'Mixed',
    weight: 25,
    price: 0,
    status: 'Accepted',
  },
  {
    id: 'ORD-006',
    date: '2023-10-29',
    category: 'Paper',
    weight: 18,
    price: 0,
    status: 'Pending',
  },
];

export const mockTransactions: Transaction[] = [
  {
    id: 'TRN-001',
    date: '2023-10-26',
    description: 'Payment for Pickup ORD-001',
    type: 'Pickup',
    amount: 465.00,
    commission: 13.95,
  },
  {
    id: 'TRN-002',
    date: '2023-10-25',
    description: 'Wallet Withdrawal',
    type: 'Withdrawal',
    amount: 1000.00,
  },
  {
    id: 'TRN-003',
    date: '2023-10-22',
    description: 'Payment for Pickup ORD-003',
    type: 'Pickup',
    amount: 183.00,
    commission: 5.49,
  },
  {
    id: 'TRN-004',
    date: '2023-10-21',
    description: 'Payment for Pickup ORD-004',
    type: 'Pickup',
    amount: 250.00,
    commission: 7.50,
  },
  {
    id: 'TRN-005',
    date: '2023-10-20',
    description: 'Commission for ORD-001',
    type: 'Commission',
    amount: 13.95,
  }
];
