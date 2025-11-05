import Link from "next/link";
import Image from "next/image";
import { Button } from "@/components/ui/button";
import {
  Carousel,
  CarouselContent,
  CarouselItem,
  CarouselNext,
  CarouselPrevious,
} from "@/components/ui/carousel";
import { Card, CardContent } from "@/components/ui/card";
import { Logo } from "@/components/logo";
import { PlaceHolderImages } from "@/lib/placeholder-images";

const onboardingSlides = [
  {
    id: 1,
    title: "Book your scrap pickup in seconds.",
    image: PlaceHolderImages.find((img) => img.id === "onboarding1"),
  },
  {
    id: 2,
    title: "We collect directly from your doorstep.",
    image: PlaceHolderImages.find((img) => img.id === "onboarding2"),
  },
  {
    id: 3,
    title: "Get paid instantly — Smart & Eco-Friendly.",
    image: PlaceHolderImages.find((img) => img.id === "onboarding3"),
  },
];

export default function LandingPage() {
  return (
    <main className="flex min-h-screen w-full flex-col items-center justify-center bg-background p-4 sm:p-6 md:p-8">
      <div className="flex flex-col items-center justify-center w-full max-w-md mx-auto">
        <Logo className="mb-4 h-16 w-16" />
        <h1 className="text-3xl font-bold font-headline text-center text-primary">
          Welcome to Kabedwoul
        </h1>
        <p className="mt-2 text-center text-muted-foreground">
          The Smart Way to Sell Scrap in J&K
        </p>

        <Carousel className="w-full mt-8">
          <CarouselContent>
            {onboardingSlides.map((slide) => (
              <CarouselItem key={slide.id}>
                <Card className="overflow-hidden">
                  <CardContent className="relative flex aspect-[16/10] items-center justify-center p-0">
                    {slide.image && (
                       <Image
                        src={slide.image.imageUrl}
                        alt={slide.image.description}
                        fill
                        className="object-cover"
                        data-ai-hint={slide.image.imageHint}
                      />
                    )}
                    <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent" />
                    <h3 className="absolute bottom-4 text-xl font-semibold font-headline text-white text-center p-4">
                      {slide.title}
                    </h3>
                  </CardContent>
                </Card>
              </CarouselItem>
            ))}
          </CarouselContent>
          <CarouselPrevious className="left-2" />
          <CarouselNext className="right-2" />
        </Carousel>

        <div className="mt-8 grid w-full grid-cols-1 gap-4 sm:grid-cols-2">
          <Button asChild size="lg" className="h-12 text-base">
            <Link href="/customer/dashboard">Sell Scrap</Link>
          </Button>
          <Button asChild variant="secondary" size="lg" className="h-12 text-base">
            <Link href="/collector/dashboard">Collect Scrap</Link>
          </Button>
        </div>

        <div className="mt-12 text-center">
            <p className="text-sm text-muted-foreground">
                Already have an account?{" "}
                <Link href="/login" className="font-semibold text-primary hover:underline">
                    Login
                </Link>
            </p>
        </div>
      </div>
    </main>
  );
}
