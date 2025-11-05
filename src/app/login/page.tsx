import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Logo } from "@/components/logo";
import Link from "next/link";

export default function LoginPage() {
    return (
        <main className="flex min-h-screen w-full flex-col items-center justify-center bg-background p-4 sm:p-6 md:p-8">
            <div className="w-full max-w-md">
                <Card>
                    <CardHeader className="text-center">
                        <Logo className="mb-4 h-12 w-12 mx-auto" />
                        <CardTitle className="font-headline text-2xl">Login to your Account</CardTitle>
                        <CardDescription>Select your role and enter your credentials.</CardDescription>
                    </CardHeader>
                    <CardContent className="space-y-4">
                        <div className="space-y-2">
                            <Label htmlFor="email">Email</Label>
                            <Input id="email" type="email" placeholder="user@example.com" />
                        </div>
                         <div className="space-y-2">
                            <Label htmlFor="password">Password</Label>
                            <Input id="password" type="password" />
                        </div>
                    </CardContent>
                    <CardFooter className="flex flex-col gap-4">
                        <Button className="w-full" asChild>
                            <Link href="/customer/dashboard">Login as Customer</Link>
                        </Button>
                        <Button className="w-full" variant="secondary" asChild>
                             <Link href="/collector/dashboard">Login as Collector</Link>
                        </Button>
                    </CardFooter>
                </Card>
            </div>
        </main>
    )
}
