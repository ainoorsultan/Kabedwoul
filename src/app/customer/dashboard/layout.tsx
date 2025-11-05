'use client';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  Calculator,
  History,
  PackagePlus,
  Map,
} from 'lucide-react';
import DashboardLayout from '@/app/dashboard/layout';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

const customerNavItems = [
  { href: '/customer/dashboard', icon: <PackagePlus className="w-5 h-5"/>, label: 'Book' },
  { href: '/customer/orders', icon: <History className="w-5 h-5"/>, label: 'Orders' },
  { href: '/customer/price-estimator', icon: <Calculator className="w-5 h-5"/>, label: 'Estimate' },
  { href: '/customer/tracking', icon: <Map className="w-5 h-5"/>, label: 'Track' },
];

function CustomerNav() {
    const pathname = usePathname();
    return (
        <div className="grid grid-cols-4 items-center justify-around bg-card p-2">
            {customerNavItems.map((item) => (
              <Link href={item.href} key={item.href}>
                 <Button variant="ghost" className={cn("flex flex-col items-center h-auto w-full", pathname === item.href ? "text-primary" : "text-muted-foreground")}>
                    {item.icon}
                    <span className="text-xs mt-1">{item.label}</span>
                </Button>
              </Link>
            ))}
        </div>
    );
}

export default function CustomerDashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <DashboardLayout
        customerNav={<CustomerNav />}
        collectorNav={<></>}
    >
        {children}
    </DashboardLayout>
  )
}
