'use client';

import { useEffect, useRef, useState } from 'react';
import { useFormState, useFormStatus } from 'react-dom';
import Image from 'next/image';
import { Paperclip, Bot, IndianRupee, Loader2 } from 'lucide-react';
import { getScrapPrice, PriceEstimationState } from '@/app/actions/kabedwoul';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { useToast } from '@/hooks/use-toast';
import { fileToDataUri } from '@/lib/utils';
import { scrapCategories } from '@/lib/data';
import { PlaceHolderImages } from '@/lib/placeholder-images';

const initialState: PriceEstimationState = {};

function SubmitButton() {
  const { pending } = useFormStatus();
  return (
    <Button type="submit" size="lg" disabled={pending} className="w-full bg-accent hover:bg-accent/90 text-accent-foreground">
      {pending ? <Loader2 className="mr-2 h-4 w-4 animate-spin" /> : 'Estimate Price'}
    </Button>
  );
}

export function PriceEstimatorForm() {
  const { toast } = useToast();
  const [state, formAction] = useFormState(getScrapPrice, initialState);
  const [preview, setPreview] = useState<string | null>(null);
  const formRef = useRef<HTMLFormElement>(null);

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const dataUri = await fileToDataUri(file);
      setPreview(dataUri);
    } else {
      setPreview(null);
    }
  };

  useEffect(() => {
    if (state.message) {
      if(state.result) {
        toast({
            title: 'Estimation Complete!',
            description: `Estimated price is ₹${state.result.estimatedPrice}.`,
        });
      } else if (state.error) {
        toast({
            title: 'Estimation Failed',
            description: state.error,
            variant: 'destructive',
        });
      }
    }
    if (state.result) {
        formRef.current?.reset();
        setPreview(null);
    }
  }, [state, toast]);

  const defaultImage = PlaceHolderImages.find(p => p.id === 'metal_scrap');

  return (
    <div className="grid md:grid-cols-2 gap-8">
      <Card className="shadow-lg">
        <CardHeader>
          <CardTitle className="font-headline text-2xl">AI Price Estimator</CardTitle>
          <CardDescription>Get an instant price estimate for your scrap material.</CardDescription>
        </CardHeader>
        <form ref={formRef} action={formAction}>
            <input type="hidden" name="photoDataUri" value={preview || ''} />
          <CardContent className="space-y-6">
            <div className="space-y-2">
              <Label htmlFor="photo">Upload Scrap Photo</Label>
               <div className="relative w-full aspect-video rounded-lg border-2 border-dashed border-border flex items-center justify-center overflow-hidden">
                {preview ? (
                    <Image src={preview} alt="Scrap preview" layout="fill" objectFit="cover" />
                ) : (
                    <div className="text-center text-muted-foreground">
                        <Paperclip className="mx-auto h-8 w-8" />
                        <p>Click to upload a photo</p>
                    </div>
                )}
                 <Input id="photo" name="photo" type="file" className="absolute inset-0 w-full h-full opacity-0 cursor-pointer" onChange={handleFileChange} accept="image/*" required/>
               </div>
            </div>

            <div className="space-y-2">
              <Label htmlFor="category">Scrap Category</Label>
              <Select name="category" required>
                <SelectTrigger id="category">
                  <SelectValue placeholder="Select a category" />
                </SelectTrigger>
                <SelectContent>
                  {scrapCategories.map((cat) => (
                    <SelectItem key={cat} value={cat.toLowerCase()}>
                      {cat}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            
            <div className="space-y-2">
                <Label htmlFor="location">Location</Label>
                <Input id="location" name="location" placeholder="e.g., Jammu, Srinagar" defaultValue="Jammu & Kashmir" required />
            </div>

          </CardContent>
          <CardFooter>
            <SubmitButton />
          </CardFooter>
        </form>
      </Card>

      <div className="space-y-6">
        <h3 className="font-headline text-xl font-semibold">Estimation Result</h3>
        {state.result ? (
            <Card className="bg-primary/5 border-primary">
                 <CardHeader className="flex-row items-start gap-4 space-y-0">
                    <div className="bg-primary text-primary-foreground p-3 rounded-lg">
                        <IndianRupee className="h-6 w-6" />
                    </div>
                    <div>
                        <CardTitle className="font-headline text-4xl">₹{state.result.estimatedPrice.toFixed(2)}</CardTitle>
                        <CardDescription>Estimated Scrap Value</CardDescription>
                    </div>
                </CardHeader>
                <CardContent>
                    <div className="flex items-start gap-3 mt-4">
                        <Bot className="h-5 w-5 flex-shrink-0 text-primary mt-1" />
                        <div>
                            <p className="font-semibold">AI Reasoning:</p>
                            <p className="text-sm text-muted-foreground">{state.result.reasoning}</p>
                        </div>
                    </div>
                </CardContent>
            </Card>
        ) : (
            <Card className="flex flex-col items-center justify-center text-center p-8 border-dashed min-h-[200px]">
                <Bot className="h-10 w-10 text-muted-foreground mb-4" />
                <h4 className="font-semibold text-lg">Your result will appear here</h4>
                <p className="text-sm text-muted-foreground mt-1">Upload a photo and fill out the form to get started.</p>
            </Card>
        )}
      </div>
    </div>
  );
}
