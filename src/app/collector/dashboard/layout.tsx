import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  SidebarMenu,
  SidebarMenuItem,
  SidebarMenuButton,
} from '@/components/ui/sidebar';
import {
  LayoutGrid,
  ShieldCheck,
  Wallet,
} from 'lucide-react';
import DashboardLayout from '@/app/dashboard/layout';


const collectorNavItems = [
    { href: '/collector/dashboard', icon: <LayoutGrid />, label: 'Dashboard' },
    { href: '/collector/fraud-detection', icon: <ShieldCheck />, label: 'Fraud Detection' },
    { href: '/collector/earnings', icon: <Wallet />, label: 'Earnings' },
];

function CollectorNav() {
    const pathname = usePathname();
    return (
        <SidebarMenu>
            <SidebarMenuItem className="font-semibold text-sm text-sidebar-foreground/70 px-2 mt-4 mb-2">Collector</SidebarMenuItem>
            {collectorNavItems.map((item) => (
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
