import type { Order } from './types';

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
