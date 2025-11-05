import { Badge } from '@/components/ui/badge';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { mockTransactions } from '@/lib/data';
import { TransactionType } from '@/lib/types';
import { ArrowDownLeft, ArrowUpRight } from 'lucide-react';
import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';

const getTransactionIcon = (type: TransactionType) => {
    switch (type) {
        case 'Pickup':
            return <ArrowUpRight className="h-4 w-4 text-green-500" />;
        case 'Withdrawal':
            return <ArrowDownLeft className="h-4 w-4 text-red-500" />;
        case 'Commission':
            return <ArrowDownLeft className="h-4 w-4 text-orange-500" />;
        default:
            return null;
    }
}

export default function EarningsPage() {
  const totalEarnings = mockTransactions.reduce((acc, t) => t.type === 'Pickup' ? acc + t.amount : acc - t.amount, 0);

  return (
    <div className="space-y-6">
        <Card className="shadow-none border-none">
            <CardHeader>
                <CardTitle className="font-headline text-lg">My Earnings</CardTitle>
                <CardDescription>Your total earnings and transaction history.</CardDescription>
            </CardHeader>
            <CardContent>
                <div className="p-6 bg-primary/10 rounded-xl text-center">
                    <p className="text-sm text-primary">Total Earnings</p>
                    <p className="text-4xl font-bold font-headline text-primary mt-1">₹{totalEarnings.toFixed(2)}</p>
                </div>
            </CardContent>
        </Card>

        <Card className="shadow-none border-none">
            <CardHeader>
                <CardTitle className="font-headline text-lg">Transaction History</CardTitle>
            </CardHeader>
            <CardContent>
                <Table>
                <TableHeader>
                    <TableRow>
                    <TableHead>Transaction</TableHead>
                    <TableHead className="text-right">Amount</TableHead>
                    </TableRow>
                </TableHeader>
                <TableBody>
                    {mockTransactions.map((transaction) => (
                    <TableRow key={transaction.id}>
                        <TableCell>
                            <div className="flex items-center gap-3">
                                <div className="p-2 bg-muted rounded-full">
                                    {getTransactionIcon(transaction.type)}
                                </div>
                                <div>
                                    <p className="font-medium">{transaction.description}</p>
                                    <p className="text-xs text-muted-foreground">{transaction.date}</p>
                                </div>
                            </div>
                        </TableCell>
                        <TableCell className={cn(
                            "text-right font-semibold",
                            transaction.type === 'Pickup' ? 'text-green-600' : 'text-destructive'
                        )}>
                            {transaction.type === 'Pickup' ? '+' : '-'} ₹{transaction.amount.toFixed(2)}
                        </TableCell>
                    </TableRow>
                    ))}
                </TableBody>
                </Table>
            </CardContent>
        </Card>
    </div>
  );
}
