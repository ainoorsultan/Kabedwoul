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
    <div className="relative h-full">
        <div className="absolute inset-0">
            {mapImage && (
                <Image
                    src={mapImage.imageUrl}
                    alt={mapImage.description}
                    fill
                    className="object-cover"
                    data-ai-hint={mapImage.imageHint}
                />
            )}
        </div>
      <div className="absolute bottom-0 left-0 right-0">
        <Card className="m-2 rounded-xl">
          <CardHeader>
            <CardTitle className="font-headline">Collector en Route</CardTitle>
            <CardDescription>Your pickup is on its way!</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
             <div className="flex items-center gap-4">
                <Avatar className="h-12 w-12">
                    {avatarImage && <AvatarImage src={avatarImage.imageUrl} alt="Collector" />}
                    <AvatarFallback>C</AvatarFallback>
                </Avatar>
                <div>
                    <p className="font-bold">Rajesh Kumar</p>
                    <div className="flex items-center gap-1 text-xs text-muted-foreground">
                        <Star className="w-3 h-3 fill-amber-400 text-amber-400" />
                        <span>4.8 (120 pickups)</span>
                    </div>
                </div>
            </div>
            <Separator />
            <div className="grid grid-cols-2 gap-4">
                <div>
                    <p className="text-xs font-medium">Est. Arrival</p>
                    <p className="text-lg font-bold text-primary">15-20 min</p>
                </div>
                 <div>
                    <p className="text-xs font-medium">Vehicle</p>
                    <p className="font-semibold text-sm">Tata Ace - JK02AB1234</p>
                </div>
            </div>
            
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
