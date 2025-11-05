'use client';

import { useEffect, useRef, useState } from 'react';
import { useFormState, useFormStatus } from 'react-dom';
import Image from 'next/image';
import { Paperclip, Bot, ShieldCheck, ShieldAlert, ShieldQuestion, Loader2 } from 'lucide-react';
import { checkFraudulentWeight, FraudDetectionState } from '@/app/actions/kabedwoul';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { useToast } from '@/hooks/use-toast';
import { fileToDataUri } from '@/lib/utils';
import { scrapCategories } from '@/lib/data';
import { PlaceHolderImages } from '@/lib/placeholder-images';
import { Progress } from '@/components/ui/progress';

const initialState: FraudDetectionState = {};

function SubmitButton() {
  const { pending } = useFormStatus();
  return (
    <Button type="submit" size="lg" disabled={pending} className="w-full bg-accent hover:bg-accent/90 text-accent-foreground">
      {pending ? <Loader2 className="mr-2 h-4 w-4 animate-spin" /> : 'Verify Weight'}
    </Button>
  );
}

export function FraudDetectorForm() {
  const { toast } = useToast();
  const [state, formAction] = useFormState(checkFraudulentWeight, initialState);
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
            title: 'Verification Complete!',
            description: state.result.isFraudulent ? 'Potential fraud detected.' : 'Weight appears consistent.',
        });
      } else if (state.error) {
        toast({
            title: 'Verification Failed',
            description: state.error,
            variant: 'destructive',
        });
      }
    }
  }, [state, toast]);

  const defaultImage = PlaceHolderImages.find(p => p.id === 'ewaste');

  return (
    <div className="grid md:grid-cols-1 gap-6">
       <Card className="w-full shadow-none border-none">
        <CardHeader>
          <CardTitle className="font-headline text-xl">AI Fraud Detection</CardTitle>
          <CardDescription>Verify if the entered weight is consistent with the scrap photo.</CardDescription>
        </CardHeader>
        <form ref={formRef} action={formAction}>
            <input type="hidden" name="photoDataUri" value={preview || ''} />
          <CardContent className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="photo">Upload Scrap Photo</Label>
               <div className="relative w-full aspect-video rounded-lg border-2 border-dashed border-border flex items-center justify-center overflow-hidden">
                {preview ? (
                    <Image src={preview} alt="Scrap preview" fill objectFit="cover" />
                ) : (
                    <div className="text-center text-muted-foreground p-4">
                        <Paperclip className="mx-auto h-8 w-8" />
                        <p className="text-sm mt-2">Click to upload photo</p>
                    </div>
                )}
                 <Input id="photo" name="photo" type="file" className="absolute inset-0 w-full h-full opacity-0 cursor-pointer" onChange={handleFileChange} accept="image/*" required/>
               </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                    <Label htmlFor="enteredWeight">Weight (KG)</Label>
                    <Input id="enteredWeight" name="enteredWeight" type="number" step="0.1" placeholder="e.g., 15.5" required />
                </div>
                <div className="space-y-2">
                    <Label htmlFor="category">Category</Label>
                    <Select name="category" required>
                        <SelectTrigger id="category">
                        <SelectValue placeholder="Select" />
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
            </div>
            
            <div className="space-y-2">
                <Label htmlFor="location">Location</Label>
                <Input id="location" name="location" placeholder="e.g., Jammu" defaultValue="Jammu & Kashmir" required />
            </div>

          </CardContent>
          <CardFooter>
            <SubmitButton />
          </CardFooter>
        </form>
      </Card>

      <div className="space-y-4">
        <h3 className="font-headline text-lg font-semibold px-6">Verification Result</h3>
        {state.result ? (
            <Card className={cn("shadow-none border-none", state.result.isFraudulent ? "bg-destructive/10" : "bg-primary/5")}>
                 <CardHeader className="flex-row items-start gap-4 space-y-0">
                    <div className={cn("text-white p-2 rounded-lg", state.result.isFraudulent ? "bg-destructive" : "bg-primary")}>
                        {state.result.isFraudulent ? <ShieldAlert className="h-5 w-5" /> : <ShieldCheck className="h-5 w-5" />}
                    </div>
                    <div>
                        <CardTitle className="font-headline text-lg">{state.result.isFraudulent ? "Fraud Alert" : "Weight Verified"}</CardTitle>
                        <CardDescription>{state.result.isFraudulent ? "Weight may be fraudulent." : "Weight seems consistent."}</CardDescription>
                    </div>
                </CardHeader>
                <CardContent>
                    <Label className="text-xs">Confidence Score</Label>
                    <Progress value={state.result.confidenceScore * 100} className={cn("h-2 mt-1", state.result.isFraudulent ? "[&>div]:bg-destructive" : "[&>div]:bg-primary")} />
                    <p className="text-xs text-right text-muted-foreground mt-1">{(state.result.confidenceScore * 100).toFixed(0)}%</p>
                    
                    <div className="flex items-start gap-3 mt-4 p-3 bg-background/50 rounded-md">
                        <Bot className="h-5 w-5 flex-shrink-0 text-foreground mt-0.5" />
                        <div>
                            <p className="font-semibold text-sm">AI Reason:</p>
                            <p className="text-sm text-muted-foreground">{state.result.reason}</p>
                        </div>
                    </div>
                </CardContent>
            </Card>
        ) : (
            <Card className="flex flex-col items-center justify-center text-center p-8 border-dashed min-h-[150px] shadow-none">
                <ShieldQuestion className="h-8 w-8 text-muted-foreground mb-2" />
                <h4 className="font-semibold">Result will appear here</h4>
                <p className="text-sm text-muted-foreground mt-1">Fill the form to verify a pickup.</p>
            </Card>
        )}
      </div>
    </div>
  );
}
