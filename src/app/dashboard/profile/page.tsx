import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { PlaceHolderImages } from '@/lib/placeholder-images';
import { Edit, LogOut, Wallet } from 'lucide-react';

export default function ProfilePage() {
  const avatarImage = PlaceHolderImages.find((img) => img.id === 'user_avatar');

  return (
    <div className="w-full space-y-6">
      <Card>
        <CardHeader className="flex flex-row items-center justify-between">
            <div className="flex items-center gap-4">
                 <Avatar className="h-16 w-16">
                    {avatarImage && <AvatarImage src={avatarImage.imageUrl} alt="User Name" />}
                    <AvatarFallback>UN</AvatarFallback>
                </Avatar>
                <div>
                    <CardTitle className="font-headline text-xl">User Name</CardTitle>
                    <CardDescription>Jammu, Jammu & Kashmir</CardDescription>
                </div>
            </div>
            <Button variant="outline" size="sm">
                <Edit className="mr-2 h-4 w-4" />
                Edit
            </Button>
        </CardHeader>
        <CardContent>
            <div className="grid grid-cols-3 gap-2 text-center">
                <div className="bg-background rounded-lg p-2">
                    <p className="text-xs text-muted-foreground">Pickups</p>
                    <p className="text-xl font-bold">42</p>
                </div>
                 <div className="bg-background rounded-lg p-2">
                    <p className="text-xs text-muted-foreground">Weight</p>
                    <p className="text-xl font-bold">210kg</p>
                </div>
                 <div className="bg-background rounded-lg p-2">
                    <p className="text-xs text-muted-foreground">Earned</p>
                    <p className="text-xl font-bold text-primary">₹5.2k</p>
                </div>
            </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardHeader>
            <CardTitle className="font-headline text-lg">Wallet & Payments</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
            <div className="flex items-center justify-between p-4 bg-primary/10 rounded-lg">
                <div className="flex items-center gap-3">
                    <Wallet className="h-6 w-6 text-primary"/>
                    <div>
                        <p className="text-sm text-muted-foreground">Balance</p>
                        <p className="text-xl font-bold">₹150.00</p>
                    </div>
                </div>
                <Button size="sm">Add</Button>
            </div>
            <h3 className="font-semibold text-base">Payment History</h3>
             <p className="text-sm text-muted-foreground text-center py-4">
                No recent transactions.
             </p>
        </CardContent>
      </Card>

      <Card>
        <CardHeader>
            <CardTitle className="font-headline text-lg">Account</CardTitle>
        </CardHeader>
        <CardContent>
            <Button variant="destructive" className="w-full">
                <LogOut className="mr-2 h-4 w-4" />
                Logout
            </Button>
        </CardContent>
      </Card>
    </div>
  );
}
