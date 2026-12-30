import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import OpenAI from 'openai';

const app = express();
const PORT = process.env.PORT || 3000;
const OPENAI_MODEL = process.env.OPENAI_MODEL || 'gpt-5.6-luna';

app.use(cors());
app.use(express.json({ limit: '15mb' }));

function getOpenAIClient() {
  const apiKey = process.env.OPENAI_API_KEY?.trim();

  if (!apiKey) {
    throw new Error(
      'OPENAI_API_KEY is not configured on the Metrify backend.',
    );
  }

  return new OpenAI({
    apiKey,
  });
}

function cleanString(value) {
  if (typeof value !== 'string') {
    return '';
  }

  return value.trim();
}

function parseVisionJson(text) {
  const cleaned = text
    .replace(/^```json\s*/i, '')
    .replace(/^```\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  try {
    return JSON.parse(cleaned);
  } catch (_) {
    const firstBrace = cleaned.indexOf('{');
    const lastBrace = cleaned.lastIndexOf('}');

    if (firstBrace >= 0 && lastBrace > firstBrace) {
      return JSON.parse(
        cleaned.slice(firstBrace, lastBrace + 1),
      );
    }

    throw new Error(
      'The vision model returned an unreadable result.',
    );
  }
}

app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    service: 'Metrify Backend',
    status: 'running',
    timestamp: new Date().toISOString(),
  });
});

app.post('/api/vision/identify', async (req, res) => {
  try {
    const imageBase64 =
      typeof req.body?.imageBase64 === 'string'
        ? req.body.imageBase64.trim()
        : '';

    const mimeType =
      typeof req.body?.mimeType === 'string'
        ? req.body.mimeType.trim().toLowerCase()
        : 'image/jpeg';

    const ocrText =
      typeof req.body?.ocrText === 'string'
        ? req.body.ocrText.trim()
        : '';

    const barcode =
      typeof req.body?.barcode === 'string'
        ? req.body.barcode.trim()
        : '';

    if (!imageBase64) {
      return res.status(400).json({
        success: false,
        error: 'imageBase64 is required.',
      });
    }

    if (!mimeType.startsWith('image/')) {
      return res.status(400).json({
        success: false,
        error: 'mimeType must be an image MIME type.',
      });
    }

    const client = getOpenAIClient();

    const supportingEvidence = [];

    if (ocrText) {
      supportingEvidence.push(
        `OCR text from the same image:\n${ocrText}`,
      );
    }

    if (barcode) {
      supportingEvidence.push(
        `Barcode or 2D-code value from the same image:\n${barcode}`,
      );
    }

    const evidenceText =
      supportingEvidence.length > 0
        ? `\n\nSupporting machine-readable evidence:\n${supportingEvidence.join('\n\n')}`
        : '';

    const response = await client.responses.create({
      model: OPENAI_MODEL,
      input: [
        {
          role: 'user',
          content: [
            {
              type: 'input_text',
              text: `You are the product-identity vision component of Metrify, a compliance and inspection platform.

Look carefully at the supplied product image.

Your PRIMARY task is visual product identification.

Identify the most likely:
1. exact consumer product or branded product, when the package appearance supports it;
2. brand, when visible;
3. product category;
4. whether the item appears packaged or loose/local food;
5. visual identity evidence you can actually see.

Examples of the desired specificity:
- "Milk Bikis biscuits" rather than merely "food"
- "Parle-G biscuits" rather than merely "biscuit"
- "Amul Taaza milk" rather than merely "milk"

Do NOT invent a brand or exact product when the image does not support it.

Use OCR and barcode values only as supporting evidence. Do not let supporting text override a clearly conflicting visual appearance without flagging the conflict.

Return ONLY valid JSON. Do not return markdown, explanations, or code fences.

Use exactly this JSON structure:
{
  "product_name": "string",
  "brand": "string",
  "category": "string",
  "packaging_type": "PACKAGED|LOOSE_OR_LOCAL|UNCLEAR",
  "identity_confidence": "HIGH|MODERATE|LOW",
  "visual_evidence": ["string"],
  "supporting_evidence_used": ["OCR", "BARCODE_OR_2D", "NONE"],
  "identity_conflict": false,
  "identity_conflict_reason": "string"
}

Rules:
- product_name should be "Unknown product" when exact identity is not supportable.
- brand should be "Unknown brand" when not visible or not supportable.
- category should remain useful even when exact identity is uncertain.
- identity_confidence describes confidence in the identification, not food safety.
- Never claim freshness, safety, expiry, spoilage, contamination, or edibility.
- Never treat visual identity as proof of legal compliance.${evidenceText}`,
            },
            {
              type: 'input_image',
              detail: 'auto',
              image_url: `data:${mimeType};base64,${imageBase64}`,
            },
          ],
        },
      ],
    });

    const outputText = cleanString(response.output_text);

    if (!outputText) {
      throw new Error(
        'The vision model returned no text output.',
      );
    }

    const result = parseVisionJson(outputText);

    const productName =
      cleanString(result.product_name) ||
      'Unknown product';

    const brand =
      cleanString(result.brand) ||
      'Unknown brand';

    const category =
      cleanString(result.category) ||
      'Unknown category';

    const packagingType =
      ['PACKAGED', 'LOOSE_OR_LOCAL', 'UNCLEAR'].includes(
        result.packaging_type,
      )
        ? result.packaging_type
        : 'UNCLEAR';

    const identityConfidence =
      ['HIGH', 'MODERATE', 'LOW'].includes(
        result.identity_confidence,
      )
        ? result.identity_confidence
        : 'LOW';

    const visualEvidence = Array.isArray(
      result.visual_evidence,
    )
      ? result.visual_evidence
          .filter(
            (item) => typeof item === 'string',
          )
          .map((item) => item.trim())
          .filter(Boolean)
      : [];

    const supportingEvidenceUsed = Array.isArray(
      result.supporting_evidence_used,
    )
      ? result.supporting_evidence_used
          .filter(
            (item) => typeof item === 'string',
          )
          .map((item) => item.trim())
          .filter(Boolean)
      : [];

    const identityConflict =
      result.identity_conflict === true;

    const identityConflictReason =
      cleanString(
        result.identity_conflict_reason,
      );

    return res.json({
      success: true,
      model: OPENAI_MODEL,
      productName,
      brand,
      category,
      packagingType,
      identityConfidence,
      visualEvidence,
      supportingEvidenceUsed,
      identityConflict,
      identityConflictReason,
    });
  } catch (error) {
    console.error(
      'Metrify vision identification error:',
      error,
    );

    return res.status(500).json({
      success: false,
      error:
        error instanceof Error
          ? error.message
          : 'Vision identification failed.',
    });
  }
});

app.listen(PORT, () => {
  console.log(
    `Metrify backend running on http://localhost:${PORT}`,
  );
});