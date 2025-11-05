import { Badge } from '@/components/ui/badge';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { mockOrders } from '@/lib/data';
import { OrderStatus } from '@/lib/types';

const getStatusBadgeVariant = (status: OrderStatus) => {
    switch (status) {
        case 'Paid':
            return 'default';
        case 'Picked':
            return 'secondary';
        case 'Accepted':
            return 'outline';
        case 'Pending':
            return 'destructive';
        default:
            return 'outline';
    }
}

export default function OrdersPage() {
  return (
    <Card>
      <CardHeader>
        <CardTitle className="font-headline text-2xl">My Orders</CardTitle>
        <CardDescription>View your scrap pickup history.</CardDescription>
      </CardHeader>
      <CardContent>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead className="w-[100px]">Order ID</TableHead>
              <TableHead>Category</TableHead>
              <TableHead>Status</TableHead>
              <TableHead>Weight (kg)</TableHead>
              <TableHead>Date</TableHead>
              <TableHead className="text-right">Price (INR)</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {mockOrders.map((order) => (
              <TableRow key={order.id}>
                <TableCell className="font-medium">{order.id}</TableCell>
                <TableCell>{order.category}</TableCell>
                <TableCell>
                  <Badge variant={getStatusBadgeVariant(order.status)}>{order.status}</Badge>
                </TableCell>
                <TableCell>{order.weight > 0 ? order.weight.toFixed(2) : '-'}</TableCell>
                <TableCell>{order.date}</TableCell>
                <TableCell className="text-right">{order.price > 0 ? `₹${order.price.toFixed(2)}` : '-'}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </CardContent>
    </Card>
  );
}
