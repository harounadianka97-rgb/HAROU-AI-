# HAROU-AI-
HAROU AI est une application Flutter de conversation naturelle.

## Cerveau gratuit avec Ollama

1. Installe Ollama : https://ollama.com/download
2. Télécharge un petit modèle :
   ```bash
   ollama pull llama3.2:1b
   ```
3. Lance l’application :
   ```bash
   flutter pub get
   flutter run -d chrome
   ```

Le modèle par défaut est `llama3.2:1b`, entièrement gratuit et exécuté sur votre machine.

Pour utiliser un autre modèle ou une autre adresse Ollama :

```bash
flutter run -d chrome \
  --dart-define=OLLAMA_MODEL=qwen2.5:1.5b \
  --dart-define=OLLAMA_BASE_URL=http://localhost:11434
```
