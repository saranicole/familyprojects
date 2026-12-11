// Contact form handler for jerristreeter.com.
// POST /api/contact  (multipart or urlencoded form) -> verifies Turnstile -> emails Jerri.

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });

const clean = (v, max = 2000) => String(v ?? "").replace(/\r/g, "").trim().slice(0, max);

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname !== "/api/contact") return json({ error: "Not found." }, 404);
    if (request.method !== "POST") return json({ error: "Method not allowed." }, 405);

    const origin = request.headers.get("origin");
    if (origin && origin !== env.ALLOWED_ORIGIN) return json({ error: "Forbidden." }, 403);

    let form;
    try { form = await request.formData(); } catch { return json({ error: "Could not read the form." }, 400); }

    // Honeypot: real people never fill this hidden field.
    if (clean(form.get("website"))) return json({ ok: true });

    const name = clean(form.get("name"), 200);
    const email = clean(form.get("email"), 200);
    const message = clean(form.get("message"), 5000);
    if (!name || !message || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      return json({ error: "Please fill in your name, a valid email and a message." }, 400);
    }

    // Cloudflare Turnstile check.
    const ts = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
      method: "POST",
      body: new URLSearchParams({
        secret: env.TURNSTILE_SECRET,
        response: clean(form.get("cf-turnstile-response"), 4096),
        remoteip: request.headers.get("cf-connecting-ip") ?? "",
      }),
    }).then((r) => r.json()).catch(() => ({ success: false }));
    if (!ts.success) return json({ error: "Please complete the \"I'm human\" check." }, 400);

    const lines = [
      `Name: ${name}`,
      `Email: ${email}`,
      `Phone: ${clean(form.get("phone"), 50) || "-"}`,
      `Dog: ${clean(form.get("dog"), 100) || "-"}`,
      `Plan: ${clean(form.get("plan"), 50) || "-"}`,
      `Preferred dates: ${clean(form.get("dates"), 200) || "-"}`,
      "",
      message,
      "",
      "-- Sent from the contact form on jerristreeter.com. Reply to this email to answer.",
    ];

    try {
      await env.EMAIL.send({
        to: env.TO_ADDRESS,
        from: { email: env.FROM_ADDRESS, name: "Home-Stay Website" },
        replyTo: email,
        subject: `New Home-Stay inquiry from ${name}`,
        text: lines.join("\n"),
      });
    } catch (err) {
      console.error("send failed", err);
      return json({ error: "Sorry, the message could not be sent." }, 502);
    }
    return json({ ok: true });
  },
};
