'use client';

import * as React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  Sidebar,
  SidebarContent,
  SidebarHeader,
  SidebarInset,
  SidebarMenu,
  SidebarMenuItem,
  SidebarMenuButton,
  SidebarProvider,
  SidebarTrigger,
  SidebarFooter
} from '@/components/ui/sidebar';
import {
  User,
  Settings,
  PackagePlus
} from 'lucide-react';
import { Logo } from '@/components/logo';
import { Button } from '@/components/ui/button';
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';
import { PlaceHolderImages } from '@/lib/placeholder-images';

const profileNavItems = [
  { href: '/dashboard/profile', icon: <User />, label: 'Profile' },
  { href: '/dashboard/settings', icon: <Settings />, label: 'Settings' },
]

export default function DashboardLayout({
  children,
  customerNav,
  collectorNav,
}: {
  children: React.ReactNode;
  customerNav: React.ReactNode;
  collectorNav: React.ReactNode;
}) {
  const pathname = usePathname();
  const avatar = PlaceHolderImages.find((img) => img.id === 'user_avatar');

  const isCollector = pathname.startsWith('/collector');

  return (
    <SidebarProvider>
      <Sidebar>
        <SidebarHeader>
          <div className="flex items-center gap-2">
            <Logo iconOnly />
            <span className="font-bold font-headline text-lg">Kabedwoul</span>
          </div>
        </SidebarHeader>
        <SidebarContent className="p-2">
          {isCollector ? collectorNav : customerNav}
        </SidebarContent>
        <SidebarFooter>
          <div className="border-t border-sidebar-border mt-auto">
             <SidebarMenu>
                {profileNavItems.map((item) => (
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
          </div>
          <div className="p-4 flex items-center gap-3">
             <Avatar className="h-9 w-9">
                {avatar && <AvatarImage src={avatar.imageUrl} alt="User" />}
                <AvatarFallback>U</AvatarFallback>
            </Avatar>
            <div className="flex flex-col">
                <span className="text-sm font-medium text-sidebar-foreground">User Name</span>
                <span className="text-xs text-sidebar-foreground/70">user@email.com</span>
            </div>
          </div>
        </SidebarFooter>
      </Sidebar>
      <SidebarInset>
        <header className="flex h-14 items-center gap-4 border-b bg-card px-6">
            <SidebarTrigger className="md:hidden">
              <PackagePlus />
            </SidebarTrigger>
            <div>
              <h1 className="text-lg font-semibold font-headline">
                {isCollector ? 'Collector Dashboard' : 'Hi User, ready to sell your scrap?'}
              </h1>
            </div>
        </header>
        <main className="flex-1 overflow-auto p-4 md:p-6">{children}</main>
      </SidebarInset>
    </SidebarProvider>
  );
}
