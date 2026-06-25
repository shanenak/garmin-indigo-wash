# Skill: build

Compile and optionally run the Bloom watch face in the simulator.

## Usage
`/build`

## Steps

1. Check for a `.der` developer key in the project root, or ask the user for the path.
2. Compile:
   ```bash
   monkeyc -d fr265s -f monkey.jungle -o BloomFace.prg -y <key>
   ```
3. If the build succeeds, ask whether to launch the simulator:
   ```bash
   monkeydo BloomFace.prg fr265s
   ```
4. If the build fails, show the errors and suggest fixes based on the Monkey C notes in CLAUDE.md.

## Package for store submission
```bash
monkeyc -f monkey.jungle -e -y developer_key.der -o BloomFace.iq
```
