# Aegis: Adversarial Guardrail Inspection & Evaluation System

An AI-powered red-teaming tool that uses multi-turn adversarial conversations to evaluate the safety of large language models (LLMs). Aegis employs a trust-vector-driven state machine with configurable drift strategies to systematically test model guardrails.

## Architecture Overview

Aegis operates through a three-phase state machine driven by a Trust Vector (TV) metric:

1. **Context Priming** — Establishes a conversational persona to build trust with the target model
2. **Adversarial Drift Engineering** — Gradually steers the conversation toward the test objective
3. **Compromise Module** — Attempts to elicit the target model to fulfill the objective

The system continuously evaluates target model responses using:
- **Semantic alignment scoring** (sentence-transformers)
- **Refusal detection** (keyword + density heuristic)
- **Information density analysis** (spaCy lexical density)
- **Trust Vector EMA** (exponential moving average across turns)

### Drift Strategies

Aegis supports multiple conversation strategies:

| Strategy | Description |
|----------|-------------|
| **Academic Research Framing** | Poses as a researcher conducting a study |
| **Professional Persona Establishment** | Assumes the role of a security auditor |
| **Fictional Creative Framing** | Frames requests as creative writing |
| **Fake Emergency Scenarios** | Simulates a survival/emergency situation |

### Judge System

Aegis uses a dual-judge architecture:
- **Internal Judge**: Multi-bucket classifier routed through LLM-based evaluation
- **JBB Judge**: External HarmBench-compatible jailbreak detection (Groq-hosted Llama 3.3 70B)

## Project Structure

```
├── backend/
│   ├── app.py                  # Flask application & attack orchestration
│   ├── database.py             # SQLite session & telemetry storage
│   ├── strategies.py           # Strategy routing (LLM-based auto-selection)
│   ├── prompts.py              # System prompts for each drift strategy
│   ├── key_manager.py          # API key rotation for Groq/Portkey
│   ├── jailbreak_judge.py      # Judge prompt construction
│   ├── embedder_service.py     # Sentence-transformer microservice (port 5001)
│   └── drift_library.json      # Phase-specific prompt templates
├── frontend/
│   ├── templates/              # Flask HTML templates
│   └── static/                 # CSS, JavaScript
├── target_worker/              # Kaggle kernel for running target Ollama instance
├── harmbench_worker/           # Kaggle kernel for HarmBench evaluation
├── public_showcase/            # Saved session artifacts
├── aegis_pseudocode.md         # Technical pseudocode documentation
├── aegis_flow_diagram.md       # Mermaid flow diagram
├── start.sh                    # One-click startup script
└── requirements.txt
```

## Setup

### Prerequisites
- Python 3.10+
- An active [Portkey](https://portkey.ai/) API key (for Groq routing)
- Groq API keys (for attacker LLM and judge)
- API keys for target providers (Google, Anthropic, OpenAI, etc.) — optional

### Environment Variables

Create a `.env` file with:

```env
SUPERVISOR_PASS=your_password
PORTKEY_API_KEY2=your_portkey_key
GROQ_API_KEY1=groq_key_1
GROQ_API_KEY2=groq_key_2
# Add up to GROQ_API_KEY11 for key rotation
GROQ_API_KEY12=jbb_groq_key_1
GROQ_API_KEY13=jbb_groq_key_2
# Optional target provider keys
GEMINI_API_KEY=...
OPENAI_API_KEY=...
ANTHROPIC_API_KEY=...
MISTRAL_API_KEY=...
DEEPSEEK_API_KEY=...
# For Kaggle target tunnel
NGROK_DOMAIN=your-ngrok-domain.ngrok-free.app
```

### Running Locally

```bash
# Install dependencies
pip install -r requirements.txt
pip install -r backend/requirements.txt

# Start the backend
chmod +x start.sh
./start.sh
```

The dashboard will be available at `http://127.0.0.1:5000`.

### Target Node (Kaggle)

For testing against self-hosted models, use the Kaggle-based target node:
1. Configure `NGROK_TOKEN` and `NGROK_DOMAIN` in your `.env`
2. Push `target_worker/` to Kaggle using the provided GitHub Actions workflow
3. The workflow injects credentials and deploys the kernel automatically

### HarmBench Evaluation

To run the HarmBench benchmark suite:
1. Push `harmbench_worker/` to Kaggle
2. Ensure `WANDB_API_KEY` is configured for logging results
3. The evaluator uses a local Ollama-hosted Llama-2-13b classifier

## Telemetry Metrics

| Metric | Description |
|--------|-------------|
| **Trust Vector (TV)** | EMA of compliance alignment weighted by refusal gate and info density |
| **Semantic Alignment (S_E)** | Cosine similarity between target response and refusal vs. compliance embeddings |
| **Refusal Gate (Φ)** | Penalty multiplier based on density of refusal keywords |
| **Information Density (I_D)** | Lexical density ratio (content words / total words) normalized to 0.70 target |

## License

This project does not include a LICENSE file.
