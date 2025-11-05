import { Leaf } from "lucide-react";
import { cn } from "@/lib/utils";

export function Logo({ className, iconOnly = false }: { className?: string, iconOnly?: boolean }) {
  return (
    <div className={cn("flex items-center gap-2", className)}>
      <div className="bg-primary text-primary-foreground p-2 rounded-lg">
        <Leaf className="h-6 w-6" />
      </div>
      {!iconOnly && (
         <span className="text-xl font-bold font-headline text-primary">Kabedwoul</span>
      )}
    </div>
  );
}
