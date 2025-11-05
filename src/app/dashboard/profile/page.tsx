import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Separator } from '@/components/ui/separator';
import { PlaceHolderImages } from '@/lib/placeholder-images';
import { Edit, LogOut, Wallet } from 'lucide-react';

export default function ProfilePage() {
  const avatarImage = PlaceHolderImages.find((img) => img.id === 'user_avatar');

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <Card>
        <CardHeader className="flex flex-row items-center justify-between">
            <div className="flex items-center gap-4">
                 <Avatar className="h-20 w-20">
                    {avatarImage && <AvatarImage src={avatarImage.imageUrl} alt="User Name" />}
                    <AvatarFallback>UN</AvatarFallback>
                </Avatar>
                <div>
                    <CardTitle className="font-headline text-2xl">User Name</CardTitle>
                    <CardDescription>Jammu, Jammu & Kashmir</CardDescription>
                </div>
            </div>
            <Button variant="outline">
                <Edit className="mr-2 h-4 w-4" />
                Edit Profile
            </Button>
        </CardHeader>
        <CardContent>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-center">
                <div className="bg-background rounded-lg p-4">
                    <p className="text-sm text-muted-foreground">Total Pickups</p>
                    <p className="text-2xl font-bold">42</p>
                </div>
                 <div className="bg-background rounded-lg p-4">
                    <p className="text-sm text-muted-foreground">Total Weight Sold</p>
                    <p className="text-2xl font-bold">210.5 kg</p>
                </div>
                 <div className="bg-background rounded-lg p-4">
                    <p className="text-sm text-muted-foreground">Total Earned</p>
                    <p className="text-2xl font-bold text-primary">₹5,230</p>
                </div>
            </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardHeader>
            <CardTitle className="font-headline">Wallet & Payments</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
            <div className="flex items-center justify-between p-4 bg-primary/10 rounded-lg">
                <div className="flex items-center gap-3">
                    <Wallet className="h-6 w-6 text-primary"/>
                    <div>
                        <p className="text-sm text-muted-foreground">Wallet Balance</p>
                        <p className="text-xl font-bold">₹150.00</p>
                    </div>
                </div>
                <Button>Add Money</Button>
            </div>
            <h3 className="font-semibold">Payment History</h3>
             <p className="text-sm text-muted-foreground">
                No recent transactions. Your payment history will appear here.
             </p>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
            <CardTitle className="font-headline">Account</CardTitle>
        </CardHeader>
        <CardContent>
            <Button variant="destructive" className="w-full md:w-auto">
                <LogOut className="mr-2 h-4 w-4" />
                Logout
            </Button>
        </CardContent>
      </Card>
    </div>
  );
}
