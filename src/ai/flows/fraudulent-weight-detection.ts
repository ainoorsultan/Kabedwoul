'use server';
/**
 * @fileOverview An AI agent that detects fraudulent scrap weight entries by comparing uploaded scrap photos with the weight entered by the collector.
 *
 * - detectFraudulentWeight - A function that handles the detection of fraudulent scrap weight.
 * - DetectFraudulentWeightInput - The input type for the detectFraudulentWeight function.
 * - DetectFraudulentWeightOutput - The return type for the detectFraudulentWeight function.
 */

import {ai} from '@/ai/genkit';
import {z} from 'genkit';

const DetectFraudulentWeightInputSchema = z.object({
  photoDataUri: z
    .string()
    .describe(
      "A photo of the scrap, as a data URI that must include a MIME type and use Base64 encoding. Expected format: 'data:<mimetype>;base64,<encoded_data>'."
    ),
  enteredWeight: z
    .number()
    .describe('The weight of the scrap entered by the collector (in KG).'),
  category: z
    .string()
    .describe('The category of the scrap (e.g., Metal, Plastic, Paper).'),
  location: z
    .string()
    .describe('The location where the scrap was collected (e.g., Jammu & Kashmir).'),
});
export type DetectFraudulentWeightInput = z.infer<typeof DetectFraudulentWeightInputSchema>;

const DetectFraudulentWeightOutputSchema = z.object({
  isFraudulent: z
    .boolean()
    .describe('Whether the entered weight is likely fraudulent based on the photo.'),
  confidenceScore: z
    .number()
    .describe('A score (0-1) indicating the confidence level of the fraud detection.'),
  reason: z
    .string()
    .describe('The reason for the fraud detection (if fraudulent).'),
});
export type DetectFraudulentWeightOutput = z.infer<typeof DetectFraudulentWeightOutputSchema>;

export async function detectFraudulentWeight(input: DetectFraudulentWeightInput): Promise<DetectFraudulentWeightOutput> {
  return detectFraudulentWeightFlow(input);
}

const prompt = ai.definePrompt({
  name: 'detectFraudulentWeightPrompt',
  input: {schema: DetectFraudulentWeightInputSchema},
  output: {schema: DetectFraudulentWeightOutputSchema},
  prompt: `You are an expert fraud detection system specializing in scrap collection.

You will analyze the provided scrap photo, category, entered weight, and location to determine if the entered weight is potentially fraudulent.

Consider factors such as the visual volume of the scrap in the photo, the typical density of the scrap category, and the location's scrap market trends.

Respond with isFraudulent as true if you suspect fraud, providing a confidenceScore (0-1) and a detailed reason. Otherwise, respond with isFraudulent as false.

Scrap Category: {{{category}}}
Entered Weight (KG): {{{enteredWeight}}}
Location: {{{location}}}
Photo: {{media url=photoDataUri}}
`,
});

const detectFraudulentWeightFlow = ai.defineFlow(
  {
    name: 'detectFraudulentWeightFlow',
    inputSchema: DetectFraudulentWeightInputSchema,
    outputSchema: DetectFraudulentWeightOutputSchema,
  },
  async input => {
    const {output} = await prompt(input);
    return output!;
  }
);
