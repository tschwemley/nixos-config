{ lib, pkgs, ... }:
let
  # Qwen4-35B-A3B: 35B MoE (3B active), 256 routed + 1 shared expert per layer,
  # 1 MTP layer, vision encoder, native 1M context.
  #   https://huggingface.co/Qwen/Qwen4-35B-A3B   (safetensors, for vLLM/SGLang)
  #   https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF   (GGUF, for llama.cpp)
  # Q4_K_M is the quant ggml-org recommends (Q8_0 is the other one they publish).
  hfRepo = "ggml-org/Qwen4-35B-A3B-GGUF:Q4_K_M";

  # llama.cpp >= 1.1.1 is required: the GGUF declares tokenizer pre-type
  # `qwen4`, which 1.1.0 (the pinned nixpkgs) rejects with
  # "unknown pre-tokenizer type: 'qwen4'". See overlays/default.nix.
  ctxSize = 131072; # 128K. Native is 1M, but KV/compute buffers grow with it.

  # RX 7900 XTX -> 24 GiB VRAM, of which the desktop already holds ~1.1 GiB.
  # The Q4_K_M weights are ~30.6 GiB on disk, but the 20B n-gram (PLE) table
  # (~10.5 GiB) is streamed lazily from disk, so ~20 GiB is actually resident.
  # Measured on this box at 128K context, with decode tok/s as median of 3:
  #
  #   n-cpu-moe   VRAM      decode
  #        8      23.3 GiB  54.9 tok/s   <- no headroom, will OOM under load
  #       12      21.6 GiB  52.6 tok/s
  #       16      20.0 GiB  54.0 tok/s   <- chosen: full speed, ~4 GiB spare
  #       20      18.2 GiB  44.7 tok/s
  #       28      14.9 GiB  32.8 tok/s
  #
  # The knee is at 16: below it VRAM runs out, above it decode collapses.
  nCpuMoe = 16;

  # llama.cpp disables --cache-reuse whenever a multimodal projector is loaded,
  # so vision and KV-cache reuse are mutually exclusive. Vision wins here: the
  # server fetches the mmproj automatically and it only costs ~0.7 GiB.
  vision = true;
in
{
  environment.systemPackages = [ pkgs.llama-cpp-rocm ];

  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp-rocm;

    settings = {
      host = "127.0.0.1";
      port = 4141;

      # Name clients ask for in /v1/models, instead of the cache path.
      alias = "qwen4-35b-a3b";

      # Downloaded into /var/cache/llama-cpp on first start. Using -hf instead of
      # a local path matters here: the unit runs with DynamicUser + ProtectHome,
      # so nothing under /home is readable anyway, and the module already
      # provisions the cache dir as writable.
      hf-repo = hfRepo;

      # --- context ------------------------------------------------------
      ctx-size = ctxSize;

      # --- memory / offload ---------------------------------------------
      # Keep the expert tensors of the first N layers in system RAM; attention,
      # shared experts, embeddings and KV stay on the GPU. This is the main
      # VRAM <-> tok/s lever (table above).
      n-cpu-moe = nCpuMoe;

      # Read tensors into anonymous memory instead of mmap'ing them. Silences
      # "tensor overrides to CPU are used with mmap enabled - consider using
      # --load-mode none" and measured ~2 tok/s faster with less variance.
      # The PLE table is still paged in on demand, so RSS stays ~8 GiB.
      load-mode = "none";

      # Safety net: let llama.cpp shrink the GPU layer count if the explicit
      # settings still don't fit, keeping this much headroom per device.
      fit = "on";
      fit-target = 1536;

      # --- attention ----------------------------------------------------
      # Required for the sparse-attention / Gated DeltaNet kernels and for any
      # quantised KV cache. Big win on ROCm.
      flash-attn = "on";

      # KV cache is deliberately left at f16: the 30 Gated DeltaNet layers keep
      # a constant-size state instead of a growing KV, and only the 10 sparse
      # attention layers grow (~20 KiB/token total), so quantising it buys
      # little and hybrid models are picky about V-cache types.

      # --- batching -----------------------------------------------------
      batch-size = 2048;
      ubatch-size = 512;

      # --- speculative decoding -----------------------------------------
      # The repo ships MTP sidecars; asking for draft-mtp makes llama.cpp fetch
      # the closest one (Q4_0 here) and wire it as the draft model. Measured
      # ~70% draft acceptance, ~2.8 tokens per step. MTP is a single trained
      # head, so keep n-max low -- acceptance falls off fast beyond 2-3.
      spec-type = "draft-mtp";
      spec-draft-n-max = 2;

      # --- vision -------------------------------------------------------
      # llama.cpp warns that Qwen-VL models need at least 1024 image tokens for
      # correct grounding; without it small images are under-tokenised.
      image-min-tokens = 1024;

      # --- serving ------------------------------------------------------
      parallel = 1; # single-user box; avoids splitting the KV pool
      cont-batching = true;
      cache-prompt = true;

      metrics = true; # /metrics for Prometheus-style scrapes

      # --- sampling -----------------------------------------------------
      # Server-side defaults = the model card's *thinking* mode numbers
      # (non-thinking wants temp 0.7 / top-p 0.80 / presence-penalty 1.5).
      # Clients can still override per request.
      temp = 1.0;
      top-p = 0.95;
      top-k = 20;
      min-p = 0.0;
      repeat-penalty = 1.0;

      # drop the weights out of vram after 15 mins (will reload on the next request)
      # sleep-idle-seconds = 1800;
    }
    // lib.optionalAttrs (!vision) {
      no-mmproj = true;

      # Reuse KV chunks from the prompt cache (min chunk size in tokens). Pays
      # off heavily for agentic multi-turn where the prefix is shared, but it
      # is silently disabled whenever mmproj is loaded.
      cache-reuse = 256;
    };
  };
}
