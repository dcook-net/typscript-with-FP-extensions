import express from 'express';
import dayjs from 'dayjs';
import * as QuoteHttpAdapter from '../core/QuoteHttpAdapter.bs.js';
import type { QuoteRequestDto } from './contracts/QuoteRequestDto';
import type { EnvDto, RequestDto, ExecuteFn } from './contracts/HttpWorkflowInput';

const executeTyped = (QuoteHttpAdapter as { execute: ExecuteFn }).execute;

export const app = express();
app.use(express.json());

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', implementation: 'rescript', version: '0.1.0' });
});

app.post('/quotes', async (req, res) => {
  
  // collect all the data from the request in the impure world
  const body = req.body as QuoteRequestDto;

  const today = dayjs();
  const todayStr = today.format('YYYY-MM-DD');
  const maxStartDate = today.add(30, 'day').format('YYYY-MM-DD');

  const env: EnvDto = {
    today: todayStr,
    todayYear: today.year(),
    maxStartDate,
  };

  const requestDto: RequestDto = {
    customerId: body.customerId,
    productCode: body.productCode,
    startDate: body.startDate,
    dateOfBirth: body.dateOfBirth,
    risk: {
      postcode: body.risk.postcode,
      vehicleValue: body.risk.vehicleValue,
      hasPreviousClaims: body.risk.hasPreviousClaims,
    },
    promoCode: body.promoCode ?? undefined,
    correlationId: body.correlationId,
  };
  
  try {
    const httpResult = await executeTyped(env, requestDto);

    return res.status(httpResult.status).json(httpResult.body);
  } catch (err: unknown) {
    return res.status(500).json({
      errorCode: 'UNEXPECTED_ERROR',
      message: err instanceof Error ? err.message : 'Unexpected error',
    });
  }
});

const port = process.env.PORT || 3001;

if (require.main === module) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`ReScript sample server listening on port ${port}`);
  });
}
