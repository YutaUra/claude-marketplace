const BASE_URL = process.env.BILLING_API_URL ?? "https://billing.example.invalid";

export type Charge = { id: string; status: "succeeded" | "pending" };

export async function createCharge(input: { customerId: string; amountYen: number; description: string }): Promise<Charge> {
  const res = await fetch(`${BASE_URL}/v1/charges`, {
    method: "POST",
    headers: {
      "content-type": "application/json",
      authorization: `Bearer ${process.env.BILLING_API_KEY}`,
    },
    body: JSON.stringify(input),
  });
  if (!res.ok) throw new Error(`billing api responded ${res.status}`);
  return (await res.json()) as Charge;
}
