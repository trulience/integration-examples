# Trulience + OpenAI Integration

Next.js example integrating Trulience Avatars with OpenAI using WebRTC.

## Setup

1. Copy the example environment file:
```bash
cp .env.local.example .env.local
```

2. Configure your `.env.local` with the required values:

```env
OPENAI_API_KEY=your_openai_api_key
NEXT_PUBLIC_TRULIENCE_AVATAR_ID=your_avatar_id
NEXT_PUBLIC_TRULIENCE_SDK_URL=https://trulience.com/sdk/trulience.sdk.js
NEXT_PUBLIC_TRULIENCE_TOKEN=your_trulience_token
```

**Where to find these values:**
- **OpenAI API Key**: Get from your [OpenAI dashboard](https://platform.openai.com/)
- **Trulience Token & Avatar ID**: Available under *Account* at [trulience.com](https://www.trulience.com). Each avatar has its own unique ID provided when created.

3. Install dependencies and run:

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) to view the application.

## What This Example Does

This integration uses WebRTC to connect a Trulience avatar with OpenAI's conversational capabilities, providing real-time AI interactions through an animated avatar.
