# Lab 5 — Edge Detection and Segmentation

**Learning outcomes**
- Relate edges to high-frequency components.
- Apply gradient-based and zero-crossing operators.
- Perform automatic thresholding (Otsu) and simple segmentation.

## 1) Gradient edges: Sobel & Prewitt
- These compute finite-difference gradients; edges correspond to **large gradient magnitudes** (high-frequency changes).
- **Observation:** Produce thicker, noisier edges compared to Canny.

## 2) Canny (multi‑stage)
- Pipeline: Gaussian denoise → gradient → **non‑maximum suppression** → **hysteresis** linking.
- **Observation:** Edges are **thin and continuous**; noise is reduced.
- Try tuning thresholds, e.g. `[0.05 0.2]`.

## 3) LoG (zero‑crossings)
- Laplacian of Gaussian finds **zero-crossings** after smoothing.
- **Observation:** Can detect fine detail; sensitive to texture and sigma choice.

## 4) Otsu threshold → binary mask
- Global, histogram‑based threshold that **maximizes between‑class variance**.
- **Observation:** Works well when histogram is bimodal; otherwise may miss objects/shadows.

## 5) Simple segmentation & labeling
- Clean up with morphology: remove specks, fill holes, open (disk=2).
- **Output:** A cleaned **binary mask** and a **pseudo‑colored labeled image** (`bwlabel` + `label2rgb`).

## How to run
1. Put `lab5.m` in a folder with `peppers.png` (or it will fallback to `cameraman.tif`).
2. Run in MATLAB:
   ```matlab
   lab5
   ```
3. Figures are saved automatically into the `figures/` folder:
   - `edges_sobel_prewitt.png`
   - `edges_canny.png`
   - `edges_log.png`
   - `otsu_original_vs_binary.png`
   - `segmentation_mask_clean.png`
   - `segmentation_labeled_regions.png`

## Short answers (for GitHub README)
- **Thinnest, cleanest edges?** Canny.
- **Why Canny > simple gradients?** Noise suppression, non‑maximum suppression, and hysteresis produce thin, linked edges.
- **What is Otsu?** A global, histogram‑based threshold that maximizes inter‑class variance.

> Include screenshots of the above figures and brief notes like the bullets here.
