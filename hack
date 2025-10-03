<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>AI Mental Health Companion — Demo</title>
  <style>
    :root{--bg:#f6f8fb;--card:#ffffff;--muted:#6b7280;--accent:#6c63ff}
    *{box-sizing:border-box;font-family:Inter, system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial}
    body{margin:0;background:var(--bg);color:#111}
    .wrap{max-width:840px;margin:36px auto;padding:20px}
    .card{background:var(--card);border-radius:12px;padding:20px;box-shadow:0 6px 18px rgba(16,24,40,0.06);}
    h1{margin:0 0 6px;font-size:20px}
    p.lead{margin:0 0 18px;color:var(--muted)}
    label{display:block;margin:12px 0 6px;font-weight:600}
    textarea, select, input[type='range']{width:100%;padding:10px;border-radius:8px;border:1px solid #e6e9ef;background:#fff}
    textarea{min-height:96px;resize:vertical}
    .row{display:flex;gap:12px}
    .col{flex:1}
    .actions{display:flex;gap:12px;align-items:center;margin-top:14px}
    button{background:var(--accent);color:white;border:0;padding:10px 14px;border-radius:10px;cursor:pointer}
    button:disabled{opacity:0.6;cursor:not-allowed}
    .result{margin-top:18px}
    .assistant{white-space:pre-wrap;padding:14px;border-radius:8px;background:#fbfcff;border:1px solid #ecf0ff}
    .alert{padding:12px;border-radius:8px}
    .danger{background:#fff1f0;border:1px solid #ffd6d6;color:#8b1a1a}
    .loading{padding:12px;border-radius:8px;background:#fff;box-shadow:inset 0 0 0 2px rgba(108,99,255,0.06);}
    footer{color:var(--muted);font-size:13px;margin-top:12px}
    .small{font-size:13px;color:var(--muted)}
     .textarea-container {
        position: relative;
        width: 100%;
    }
    
    .mic-icon {
        position: absolute;
        right: 10px;
        top: 10px;
        cursor: pointer;
        padding: 5px;
        background: none;
        border: none;
        color: var(--accent);
    }

    .mic-icon.recording {
        color: red;
    }
  </style>
</head>
<body>
  <div class="wrap">
    <div class="card">
      <h1>AI Mental Health Companion — Student Demo</h1>
      <p class="lead">A tiny demo: answer a few simple questions, submit, and an AI (LLM) will return a supportive response and short coping steps. <strong>Note:</strong> This demo is not a medical diagnosis tool. If you're in immediate danger call emergency services (e.g., 112 in India, 911 in the US).</p>

      <form id="mh-form">
        <label for="q1">1) How have you been feeling lately? (a few sentences)</label>
<div class="textarea-container">
    <textarea id="q1" placeholder="e.g., I've been feeling really tired and anxious about exams..."></textarea>
    <button type="button" class="mic-icon" id="micButton">
        <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3z"/>
            <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
            <line x1="12" y1="19" x2="12" y2="23"/>
            <line x1="8" y1="23" x2="16" y2="23"/>
        </svg>
    </button>
</div>

        <div class="row">
          <div class="col">
            <label for="sleep">2) Sleep quality</label>
            <select id="sleep">
              <option>Good</option>
              <option>Fair</option>
              <option>Poor</option>
            </select>
          </div>
          <div class="col">
            <label for="interest">3) Lost interest in activities?</label>
            <select id="interest">
              <option>No</option>
              <option>Sometimes</option>
              <option>Yes</option>
            </select>
          </div>
        </div>

        <label for="stress">4) Stress level (0 = none, 10 = very high)</label>
        <div class="row" style="align-items:center">
          <input id="stress" type="range" min="0" max="10" value="5">
          <div class="small" style="min-width:36px;text-align:center" id="stressVal">5</div>
        </div>

        <label for="selfHarm">5) Have you had thoughts of harming yourself?</label>
        <select id="selfHarm">
          <option>No</option>
          <option>Yes</option>
          <option>Prefer not to say</option>
        </select>

        <div class="actions">
          <button id="submit">Submit</button>
          <div class="small">Privacy: your input stays local unless you host a server to forward to an LLM service.</div>
        </div>
      </form>

      <div id="result" class="result"></div>

      <footer>
        Created By : United Mind
      </footer>
    </div>
  </div>

  <script>
    // Simple client-side logic to collect answers and call a backend proxy
    const form = document.getElementById('mh-form');
    const result = document.getElementById('result');

    // show range value
    const stress = document.getElementById('stress');
    const stressVal = document.getElementById('stressVal');
    stress.addEventListener('input', (e) => stressVal.textContent = e.target.value);

    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      result.innerHTML = '';

      const q1 = document.getElementById('q1').value.trim();
      const sleep = document.getElementById('sleep').value;
      const interest = document.getElementById('interest').value;
      const stressValNum = document.getElementById('stress').value;
      const selfHarm = document.getElementById('selfHarm').value;

      if (!q1) {
        alert('Please tell us a few words about how you feel.');
        return;
      }

      // Immediate safety check for self-harm
      if (selfHarm === 'Yes') {
        result.innerHTML = '<div class="alert danger">If you are thinking about harming yourself or are in immediate danger, please call emergency services now (e.g., 112 in India, 911 in the US) or reach out to a trusted person. The AI will still provide supportive steps below, but please prioritise immediate help.</div>';
      }

      // Construct concise user content for the LLM
      const userContent = Student responses:\n1) Feeling: ${q1}\n2) Sleep: ${sleep}\n3) Interest in activities: ${interest}\n4) Stress (0-10): ${stressValNum}\n5) Thoughts of self-harm: ${selfHarm}\n\nInstructions for assistant: You are a compassionate, non-judgmental mental health assistant for students. Do NOT provide a medical diagnosis. Based on the student's answers, produce:\n- A short empathetic opening sentence\n- 3 quick, concrete coping suggestions (breathing, a short journaling prompt, and one other small exercise)\n- A short suggestion about when to seek professional help and an emergency note if self-harm was reported\n- One follow-up question to keep the conversation going\nKeep the reply concise (<= 300 words).; 

      const systemMessage = { role: 'system', content: 'You are a compassionate mental health assistant for students. Follow instructions exactly. Do not diagnose. Keep replies safe, supportive and concise.' };
      const userMessage = { role: 'user', content: userContent };

      // Show loading
      result.innerHTML += '<div class="loading">Thinking... (calling the LLM)</div>';

      try {
        // IMPORTANT: this demo expects a backend endpoint at /api/evaluate that forwards to an LLM provider
        // The backend must keep API keys secret. See the commented server example below.
        const resp = await fetch('http://localhost:3000/api/evaluate', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ messages: [systemMessage, userMessage], model: 'deepseek/deepseek-chat-v3.1:free-4o-mini' })
        });

        if (!resp.ok) {
          const t = await resp.text();
          throw new Error(t || resp.statusText);
        }

        const data = await resp.json();

        // Parse common Chat Completions format
        let assistantText = '';
        if (data.choices && data.choices[0] && data.choices[0].message) {
          assistantText = data.choices[0].message.content;
        } else if (data.output && data.output[0] && data.output[0].content) {
          // fallback for some APIs
          assistantText = data.output[0].content[0].text || JSON.stringify(data.output[0].content);
        } else {
          assistantText = JSON.stringify(data, null, 2);
        }

        // Display assistant content
        result.innerHTML += <div class="assistant">${assistantText.replace(/\n/g, '<br>')}</div>;
      } catch (err) {
        console.error(err);
        result.innerHTML += <div class="alert danger">Error: ${err.message}</div>;
      }

    });
     const micButton = document.getElementById('micButton');
  const textarea = document.getElementById('q1');
  const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
if (SpeechRecognition) {
    const recognition = new SpeechRecognition();
    recognition.continuous = true;
    recognition.interimResults = true;
    
    let isRecording = false;

    micButton.addEventListener('click', () => {
        if (!isRecording) {
            // Start recording
            recognition.start();
            micButton.classList.add('recording');
        } else {
            // Stop recording
            recognition.stop();
            micButton.classList.remove('recording');
        }
        isRecording = !isRecording;
    });

    recognition.onresult = (event) => {
        const transcript = Array.from(event.results)
            .map(result => result[0])
            .map(result => result.transcript)
            .join('');
        
        textarea.value = transcript;
    };

    recognition.onerror = (event) => {
        console.error('Speech recognition error:', event.error);
        micButton.classList.remove('recording');
        isRecording = false;
    };

    recognition.onend = () => {
        micButton.classList.remove('recording');
        isRecording = false;
    };
} else {
    micButton.style.display = 'none';
    console.log('Speech recognition not supported');
}
  </script>
 

  <!--
    Server proxy example (copy to server.js) - Node + Express

    // Install: npm i express cors node-fetch
    const express = require('express');
    const fetch = require('node-fetch'); // if Node >=18 you can use global fetch
    const cors = require('cors');
    const app = express();
    app.use(cors());
    app.use(express.json());

    app.post('/api/evaluate', async (req, res) => {
      try {
        const { messages, model = 'gpt-4o-mini' } = req.body;
        const r = await fetch('https://api.openai.com/v1/chat/completions', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': Bearer ${process.env.OPENAI_API_KEY}
          },
          body: JSON.stringify({ model, messages, temperature: 0.7, max_tokens: 400 })
        });
        const d = await r.json();
        res.json(d);
      } catch (err) {
        console.error(err);
        res.status(500).json({ error: err.message });
      }
    });

    app.listen(3000, () => console.log('Server listening on http://localhost:3000'));

    Run: OPENAI_API_KEY=your_key node server.js

    Notes:
    - Do NOT put API keys in client-side JS. Use this proxy or serverless function.
    - For production, add rate-limiting, logging, and consent/privacy notices.
  -->
</body>
</html>                                                                                                                                                                                                                                                                                                                                                                                                                                                          
