export type OrderStatus = 'Pending' | 'Accepted' | 'Picked' | 'Paid' | 'Cancelled';

export type Order = {
  id: string;
  date: string;
  category: string;
  weight: number;
  price: number;
  status: OrderStatus;
};

export type TransactionType = 'Pickup' | 'Withdrawal' | 'Recharge' | 'Commission';

export type Transaction = {
  id: string;
  date: string;
  description: string;
  type: TransactionType;
  amount: number;
  commission?: number;
};
