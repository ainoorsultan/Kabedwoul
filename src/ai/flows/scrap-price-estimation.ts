'use server';

/**
 * @fileOverview AI-powered scrap price estimation flow.
 *
 * - estimateScrapPrice - Estimates the price of scrap based on uploaded photos and category.
 * - ScrapPriceEstimationInput - The input type for the estimateScrapPrice function.
 * - ScrapPriceEstimationOutput - The return type for the estimateScrapPrice function.
 */

import {ai} from '@/ai/genkit';
import {z} from 'genkit';

const ScrapPriceEstimationInputSchema = z.object({
  photoDataUri: z
    .string()
    .describe(
      'A photo of the scrap material, as a data URI that must include a MIME type and use Base64 encoding. Expected format: \'data:<mimetype>;base64,<encoded_data>\'.' 
    ),
  category: z.string().describe('The category of the scrap material (e.g., Metal, Plastic, Paper).'),
  location: z.string().describe('The location of the customer (e.g., city, region).'),
});
export type ScrapPriceEstimationInput = z.infer<typeof ScrapPriceEstimationInputSchema>;

const ScrapPriceEstimationOutputSchema = z.object({
  estimatedPrice: z.number().describe('The estimated price of the scrap material in INR.'),
  reasoning: z.string().describe('The reasoning behind the estimated price.'),
});
export type ScrapPriceEstimationOutput = z.infer<typeof ScrapPriceEstimationOutputSchema>;

export async function estimateScrapPrice(input: ScrapPriceEstimationInput): Promise<ScrapPriceEstimationOutput> {
  return scrapPriceEstimationFlow(input);
}

const prompt = ai.definePrompt({
  name: 'scrapPriceEstimationPrompt',
  input: {schema: ScrapPriceEstimationInputSchema},
  output: {schema: ScrapPriceEstimationOutputSchema},
  prompt: `You are an AI-powered scrap price estimator for Kabedwoul, an eco-smart scrap collection platform based in Jammu & Kashmir, India.

  You will receive a photo of the scrap material, its category, and the customer's location. Based on this information, you will estimate the price of the scrap material in INR (Indian Rupees).
  Consider current market rates, demand, and location-specific pricing factors.

  Photo: {{media url=photoDataUri}}
  Category: {{{category}}}
  Location: {{{location}}}

  Respond with the estimated price and the reasoning behind your estimation.
  `,
});

const scrapPriceEstimationFlow = ai.defineFlow(
  {
    name: 'scrapPriceEstimationFlow',
    inputSchema: ScrapPriceEstimationInputSchema,
    outputSchema: ScrapPriceEstimationOutputSchema,
  },
  async input => {
    const {output} = await prompt(input);
    return output!;
  }
);
