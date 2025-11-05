import Image from 'next/image';
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Separator } from '@/components/ui/separator';
import { PlaceHolderImages } from '@/lib/placeholder-images';
import { Phone, Star } from 'lucide-react';

export default function TrackingPage() {
  const mapImage = PlaceHolderImages.find((img) => img.id === 'map_tracking');
  const avatarImage = PlaceHolderImages.find((img) => img.id === 'user_avatar');

  return (
    <div className="grid lg:grid-cols-3 gap-6">
      <div className="lg:col-span-2">
        <Card className="h-[600px] overflow-hidden">
            {mapImage && (
                <Image
                    src={mapImage.imageUrl}
                    alt={mapImage.description}
                    width={1200}
                    height={800}
                    className="w-full h-full object-cover"
                    data-ai-hint={mapImage.imageHint}
                />
            )}
        </Card>
      </div>
      <div>
        <Card>
          <CardHeader>
            <CardTitle className="font-headline">Collector en Route</CardTitle>
            <CardDescription>Your pickup is on its way!</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
             <div className="flex items-center gap-4">
                <Avatar className="h-16 w-16">
                    {avatarImage && <AvatarImage src={avatarImage.imageUrl} alt="Collector" />}
                    <AvatarFallback>C</AvatarFallback>
                </Avatar>
                <div>
                    <p className="font-bold text-lg">Rajesh Kumar</p>
                    <div className="flex items-center gap-1 text-sm text-muted-foreground">
                        <Star className="w-4 h-4 fill-amber-400 text-amber-400" />
                        <span>4.8 (120 pickups)</span>
                    </div>
                </div>
            </div>
            <Separator />
            <div>
                <p className="text-sm font-medium">Estimated Arrival</p>
                <p className="text-2xl font-bold text-primary">15-20 mins</p>
            </div>
             <div>
                <p className="text-sm font-medium">Vehicle Details</p>
                <p className="font-semibold">Tata Ace - JK02AB1234</p>
            </div>
            <Separator />
            <Button className="w-full">
                <Phone className="mr-2 h-4 w-4" />
                Contact Collector
            </Button>
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
