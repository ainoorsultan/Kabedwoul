'use client';

import * as React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  User,
  Settings,
  PackagePlus
} from 'lucide-react';
import { Logo } from '@/components/logo';
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';
import { PlaceHolderImages } from '@/lib/placeholder-images';
import { Button } from '@/components/ui/button';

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
    <div className="bg-gray-200 dark:bg-gray-800 min-h-screen flex items-center justify-center">
        <div className="w-full max-w-sm h-[812px] bg-background shadow-2xl rounded-3xl overflow-hidden flex flex-col">
             <header className="flex h-14 items-center gap-4 border-b bg-card px-4 shrink-0">
                <Link href={isCollector ? "/collector/dashboard" : "/customer/dashboard"}>
                    <Logo iconOnly/>
                </Link>
                <div className="flex-1">
                  <h1 className="text-md font-semibold font-headline">
                    {isCollector ? 'Collector' : 'Customer'}
                  </h1>
                </div>
                 <Link href="/dashboard/profile">
                    <Avatar className="h-8 w-8">
                        {avatar && <AvatarImage src={avatar.imageUrl} alt="User" />}
                        <AvatarFallback>U</AvatarFallback>
                    </Avatar>
                </Link>
            </header>
            <main className="flex-1 overflow-auto p-4 md:p-6">{children}</main>
             <nav className="border-t">
                {isCollector ? collectorNav : customerNav}
            </nav>
        </div>
    </div>
  );
}
