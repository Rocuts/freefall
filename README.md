Evidence for https://github.com/walidboulanouar/freefall/pull/2187. Not part of the change.

- `agent-log.md`: the agent log.
- `freefall-2187-demo.mp4`: the recording.
- `demo/`: starts a real brain with `BrainProcess` and lists which variables reached it. Set the path to a Freefall checkout's `app` folder in `demo/Package.swift`, then:

```
swift run --package-path demo demo <checkout>/.venv/bin/python <checkout>/src 18765
```

It exits 1 when a made-up secret reached the brain, 0 when none did.
