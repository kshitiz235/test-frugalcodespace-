# Hardware Profile: Apple Mac mini (M4, 24GB)

## Use case fit
- Development: ✅
- Pilot: ✅ (small scope)
- Production: ⚠️ only for low-concurrency internal workloads

## Constraints
- Unified memory is shared by OS + model runtime
- Practical local model size is constrained by RAM and quantization choice

## Recommended model class
- 7B–14B quantized for stable local iteration

## Notes
Good baseline for low-cost local-first prototyping.
