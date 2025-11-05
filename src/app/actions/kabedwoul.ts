'use server';

import { z } from 'zod';
import { estimateScrapPrice, ScrapPriceEstimationInput } from '@/ai/flows/scrap-price-estimation';
import { detectFraudulentWeight, DetectFraudulentWeightInput } from '@/ai/flows/fraudulent-weight-detection';

// Price Estimation Action
const PriceEstimationSchema = z.object({
  photoDataUri: z.string().min(1, 'Photo is required.'),
  category: z.string().min(1, 'Category is required.'),
  location: z.string().min(1, 'Location is required.'),
});

export type PriceEstimationState = {
  message?: string;
  result?: {
    estimatedPrice: number;
    reasoning: string;
  };
  error?: string;
};

export async function getScrapPrice(
  prevState: PriceEstimationState,
  formData: FormData
): Promise<PriceEstimationState> {
  const validatedFields = PriceEstimationSchema.safeParse({
    photoDataUri: formData.get('photoDataUri'),
    category: formData.get('category'),
    location: formData.get('location'),
  });

  if (!validatedFields.success) {
    return {
      message: 'Invalid form data.',
      error: validatedFields.error.flatten().fieldErrors.toString(),
    };
  }

  try {
    const result = await estimateScrapPrice(validatedFields.data as ScrapPriceEstimationInput);
    return { message: 'Estimation successful!', result };
  } catch (e: unknown) {
    const error = e instanceof Error ? e.message : 'An unknown error occurred.';
    return { message: 'Estimation failed.', error };
  }
}


// Fraud Detection Action
const FraudDetectionSchema = z.object({
    photoDataUri: z.string().min(1, 'Photo is required.'),
    enteredWeight: z.coerce.number().gt(0, 'Weight must be positive.'),
    category: z.string().min(1, 'Category is required.'),
    location: z.string().min(1, 'Location is required.'),
});

export type FraudDetectionState = {
  message?: string;
  result?: {
    isFraudulent: boolean;
    confidenceScore: number;
    reason: string;
  };
  error?: string;
};

export async function checkFraudulentWeight(
  prevState: FraudDetectionState,
  formData: FormData
): Promise<FraudDetectionState> {
  const validatedFields = FraudDetectionSchema.safeParse({
    photoDataUri: formData.get('photoDataUri'),
    enteredWeight: formData.get('enteredWeight'),
    category: formData.get('category'),
    location: formData.get('location'),
  });

  if (!validatedFields.success) {
    return {
      message: 'Invalid form data.',
      error: validatedFields.error.flatten().fieldErrors.toString(),
    };
  }

  try {
    const result = await detectFraudulentWeight(validatedFields.data as DetectFraudulentWeightInput);
    return { message: 'Fraud check complete!', result };
  } catch (e: unknown) {
    const error = e instanceof Error ? e.message : 'An unknown error occurred.';
    return { message: 'Fraud check failed.', error };
  }
}
