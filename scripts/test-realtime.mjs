/**
 * Test Realtime subscriptions on the items table using raw WebSocket.
 * (supabase-js v2.99 has channel negotiation issues with local realtime)
 *
 * Usage: node scripts/test-realtime.mjs
 */

import WebSocket from "ws";

const API_URL = "http://127.0.0.1:54321";
const ANON_KEY =
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0";
const SERVICE_ROLE_KEY =
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const events = [];

// Connect to realtime via WebSocket
const ws = new WebSocket(
  `ws://127.0.0.1:54321/realtime/v1/websocket?apikey=${ANON_KEY}&vsn=1.0.0`
);

ws.on("open", () => {
  console.log("Connected to realtime WebSocket");

  // Join the items channel
  ws.send(
    JSON.stringify({
      topic: "realtime:public:items",
      event: "phx_join",
      payload: {
        config: {
          postgres_changes: [
            { event: "*", schema: "public", table: "items" },
          ],
        },
      },
      ref: "1",
    })
  );

  // Heartbeat to keep connection alive
  setInterval(() => {
    ws.send(
      JSON.stringify({
        topic: "phoenix",
        event: "heartbeat",
        payload: {},
        ref: "hb",
      })
    );
  }, 5000);
});

ws.on("message", async (data) => {
  const msg = JSON.parse(data.toString());

  if (msg.event === "postgres_changes") {
    const change = msg.payload.data;
    console.log(`\nRealtime event: ${change.type}`);
    console.log("  Record:", JSON.stringify(change.record));
    console.log("  Old:", JSON.stringify(change.old_record));
    events.push(change.type);
    return;
  }

  if (
    msg.event === "system" &&
    msg.payload.status === "ok" &&
    msg.payload.extension === "postgres_changes"
  ) {
    console.log("Subscribed to PostgreSQL changes!\n");

    // Wait for subscription to be fully active
    await new Promise((r) => setTimeout(r, 1000));

    // INSERT
    console.log(">>> Inserting item via REST...");
    const insertRes = await fetch(`${API_URL}/rest/v1/items`, {
      method: "POST",
      headers: {
        apikey: ANON_KEY,
        Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
        "Content-Type": "application/json",
        Prefer: "return=representation",
      },
      body: JSON.stringify({
        title: "Realtime Test",
        content: "Testing events",
        owner_id: "a1111111-1111-1111-1111-111111111111",
      }),
    });
    const [inserted] = await insertRes.json();
    console.log("    Inserted id:", inserted.id);

    await new Promise((r) => setTimeout(r, 1500));

    // UPDATE
    console.log(">>> Updating item...");
    await fetch(`${API_URL}/rest/v1/items?id=eq.${inserted.id}`, {
      method: "PATCH",
      headers: {
        apikey: ANON_KEY,
        Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ title: "Realtime Test (Updated)" }),
    });

    await new Promise((r) => setTimeout(r, 1500));

    // DELETE
    console.log(">>> Deleting item...");
    await fetch(`${API_URL}/rest/v1/items?id=eq.${inserted.id}`, {
      method: "DELETE",
      headers: {
        apikey: ANON_KEY,
        Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
      },
    });

    await new Promise((r) => setTimeout(r, 2000));

    // Summary
    console.log("\n=== Summary ===");
    console.log(
      `Events received: ${events.length > 0 ? events.join(", ") : "(none)"}`
    );
    const expected = ["INSERT", "UPDATE", "DELETE"];
    const allReceived = expected.every((e) => events.includes(e));
    console.log(
      allReceived
        ? "All expected events received!"
        : `Missing: ${expected.filter((e) => !events.includes(e)).join(", ")}`
    );

    ws.close();
    process.exit(allReceived ? 0 : 1);
  }
});

ws.on("error", (e) => {
  console.error("WebSocket error:", e.message);
  process.exit(1);
});

setTimeout(() => {
  console.error("Timeout");
  ws.close();
  process.exit(1);
}, 20000);
