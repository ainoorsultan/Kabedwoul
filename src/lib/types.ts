export type OrderStatus = 'Pending' | 'Accepted' | 'Picked' | 'Paid' | 'Cancelled';

export type Order = {
  id: string;
  date: string;
  category: string;
  weight: number;
  price: number;
  status: OrderStatus;
};
