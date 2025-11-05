import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  SidebarMenu,
  SidebarMenuItem,
  SidebarMenuButton,
} from '@/components/ui/sidebar';
import {
  Calculator,
  History,
  PackagePlus,
  Map,
} from 'lucide-react';
import DashboardLayout from '@/app/dashboard/layout';

const customerNavItems = [
  { href: '/customer/dashboard', icon: <PackagePlus />, label: 'Book Pickup' },
  { href: '/customer/orders', icon: <History />, label: 'My Orders' },
  { href: '/customer/price-estimator', icon: <Calculator />, label: 'Price Estimator' },
  { href: '/customer/tracking', icon: <Map />, label: 'Track Order' },
];

function CustomerNav() {
    const pathname = usePathname();
    return (
        <SidebarMenu>
            <SidebarMenuItem className="font-semibold text-sm text-sidebar-foreground/70 px-2 mb-2">Customer</SidebarMenuItem>
            {customerNavItems.map((item) => (
              <SidebarMenuItem key={item.href}>
                <SidebarMenuButton
                  asChild
                  isActive={pathname === item.href}
                  tooltip={{ children: item.label }}
                >
                  <Link href={item.href}>
                    {item.icon}
                    <span>{item.label}</span>
                  </Link>
                </SidebarMenuButton>
              </SidebarMenuItem>
            ))}
        </SidebarMenu>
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
