import 'package:wiro_realtime/core/models/model_definition.dart';
import 'package:wiro_realtime/core/models/wiro_model_catalog.dart';

/// The conversation, in one place.
///
/// This is the file to edit to turn the example into a product. Everything
/// else — the transport, the audio pipeline, the screen — stays as it is.
///
/// The values here win over the catalog's own defaults, which describe the
/// model rather than this app's use of it.
abstract final class ConversationConfig {
  /// Who the assistant is and how it should behave.
  ///
  /// The two sentences about language are worth keeping whatever else is
  /// written here: they let a speaker switch languages mid-conversation and
  /// stop the model from inventing words out of background noise.
  static const String persona =
      'Respond in the language of the latest clear spoken utterance. '
      'Allow intentional language changes. Ignore non-speech or '
      'unclear audio instead of inferring words.';

  /// Which voice answers. The full list lives in [WiroModelCatalog].
  static const String voice = 'marin';

  /// Which Wiro model runs the conversation.
  static const ModelDefinition model = WiroModelCatalog.gptRealtime21Mini;

  /// The engineering parameters, for the developer who needs them.
  ///
  /// Everything [model] accepts beyond the persona and the voice (the
  /// reasoning effort, the transcription model, audio formats and rates,
  /// turn detection) is listed with its options in [WiroModelCatalog]. A
  /// key named here replaces that catalog default when the task is
  /// created; anything left out keeps it. Keys are the catalog's field
  /// ids, values are their string form.
  ///
  /// [persona] and [voice] have their own fields above and win over
  /// entries here, so this map cannot silently contradict them.
  static const Map<String, String> parameters = {
    // 'transcription_model': 'gpt-realtime-whisper',
    // 'turn_detection_threshold': '0.6',
    // 'turn_detection_silence_ms': '400',
  };

  /// How long one conversation may run before it ends itself.
  ///
  /// A live session is a billed Wiro task and a phone can sit in a pocket
  /// with the microphone open, so the example refuses to run forever. Set
  /// it to [Duration.zero] to remove the ceiling.
  static const Duration maxSessionDuration = Duration(minutes: 10);

  /// How long a conversation is held for a speaker who left the screen,
  /// before it ends itself.
  ///
  /// Zero, so leaving the screen ends the conversation. Wiro charges a
  /// realtime task turn by turn while it runs, and what a turn costs depends
  /// on the model: `openai/gpt-realtime-2-1-mini` is priced by the tokens
  /// of each reply, while a time-priced model charges for the session time
  /// since its previous charge. A held task keeps the model session open for
  /// someone who is not there, and on a time-priced model that time is
  /// charged. The server also closes a session after 30 seconds without
  /// speech, so a long hold cannot be relied on anyway.
  ///
  /// Raising it buys continuity: returning within the window rejoins the
  /// same task, and the assistant still remembers the conversation instead
  /// of starting over as a stranger. Keep it well under the server's
  /// 30-second timeout, or the server closes the session before the speaker
  /// is back.
  static const Duration suspendGracePeriod = Duration.zero;
}
