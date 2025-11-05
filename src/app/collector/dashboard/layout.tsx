'use client';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutGrid,
  ShieldCheck,
  Wallet,
  User,
} from 'lucide-react';
import DashboardLayout from '@/app/dashboard/layout';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';


const collectorNavItems = [
    { href: '/collector/dashboard', icon: <LayoutGrid className="w-5 h-5" />, label: 'Dashboard' },
    { href: '/dashboard/fraud-detection', icon: <ShieldCheck className="w-5 h-5"/>, label: 'Verify' },
    { href: '/collector/earnings', icon: <Wallet className="w-5 h-5"/>, label: 'Earnings' },
    { href: '/dashboard/profile', icon: <User className="w-5 h-5"/>, label: 'Profile' },
];

function CollectorNav() {
    const pathname = usePathname();
    return (
        <div className="grid grid-cols-4 items-center justify-around bg-card p-2">
            {collectorNavItems.map((item) => (
            <Link href={item.href} key={item.href}>
                <Button variant="ghost" className={cn("flex flex-col items-center h-auto w-full", pathname.startsWith(item.href) ? "text-primary" : "text-muted-foreground")}>
                    {item.icon}
                    <span className="text-xs mt-1">{item.label}</span>
                </Button>
            </Link>
            ))}
        </div>
    );
}

export default function CollectorDashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <DashboardLayout
        customerNav={<></>}
        collectorNav={<CollectorNav />}
    >
        {children}
    </DashboardLayout>
  )
}
