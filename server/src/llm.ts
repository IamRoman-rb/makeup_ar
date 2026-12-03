// Cliente de Claude (SDK oficial @anthropic-ai/sdk). Todo lo demás del
// servidor habla con LlmClient, así los tests usan un cliente falso sin red.
//
// - Modelo por CLAUDE_MODEL (por defecto claude-opus-5-5). Pensamiento
//   adaptativo (siempre prendido en Opus 5.5); la profundidad se controla con
//   output_config.effort, que se pasa explícito por pedido.
// - El prompt del sistema es fijo y va con cache_control: las recetas
//   comparten el esquema completo y la guía su prompt entre mensajes.
// - Respaldo por rechazo del lado de Anthropic (fallbacks: "default", beta
//   server-side-fallback-2026-07-01): si un clasificador rechaza, el mismo
//   pedido sigue en otro modelo. Se apaga con CLAUDE_FALLBACK=false.
import Anthropic from '@anthropic-ai/sdk';

export type Effort = 'low' | 'medium' | 'high';

export interface LlmMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface LlmRequest {
  system: string;
  messages: LlmMessage[];
  effort: Effort;
  maxTokens: number;
}

export interface LlmResponse {
  text: string;
  model: string;
  refused: boolean;
  inputTokens: number;
  outputTokens: number;
  cacheReadTokens: number;
}

export interface LlmClient {
  complete(request: LlmRequest): Promise<LlmResponse>;
}

/** Claude no respondió (red, sobrecarga, límite de la cuenta, key inválida). */
export class LlmUnavailableError extends Error {}

export class ClaudeClient implements LlmClient {
  private readonly client: Anthropic;

  constructor(
    apiKey: string,
    private readonly model: string,
    private readonly fallback: boolean,
  ) {
    this.client = new Anthropic({ apiKey, timeout: 120_000, maxRetries: 2 });
  }

  async complete(request: LlmRequest): Promise<LlmResponse> {
    let response;
    try {
      response = await this.client.beta.messages.create({
        model: this.model,
        max_tokens: request.maxTokens,
        system: [{ type: 'text', text: request.system, cache_control: { type: 'ephemeral' } }],
        messages: request.messages,
        output_config: { effort: request.effort },
        ...(this.fallback ? { betas: ['server-side-fallback-2026-07-01'], fallbacks: 'default' as const } : {}),
      });
    } catch (error) {
      if (error instanceof Anthropic.BadRequestError) {
        // Pedido mal formado: es un error nuestro, no de disponibilidad.
        throw new Error(`Claude rechazó el pedido (400): ${error.message}`);
      }
      if (error instanceof Anthropic.APIError || error instanceof Anthropic.APIConnectionError) {
        throw new LlmUnavailableError(error.message);
      }
      throw error;
    }
    const text = response.content
      .filter((block): block is Anthropic.Beta.BetaTextBlock => block.type === 'text')
      .map((block) => block.text)
      .join('');
    return {
      text,
      model: response.model,
      refused: response.stop_reason === 'refusal',
      inputTokens: response.usage.input_tokens,
      outputTokens: response.usage.output_tokens,
      cacheReadTokens: response.usage.cache_read_input_tokens ?? 0,
    };
  }
}
