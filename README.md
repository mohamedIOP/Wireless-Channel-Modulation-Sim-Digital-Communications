# Wireless Channel and Modulation Simulation

> **Standalone project guide:** this README is intended to provide the project context, implementation details, diagrams, figures, tables, and interpretation needed to understand the work without opening the accompanying report.

Simulation studies for a digital communications project covering single-carrier modulation, wireless fading channels, OFDM, and forward error-control coding.

The project evaluates communication-system performance primarily through **bit-error rate (BER) versus signal-to-noise ratio** and compares simulated results with analytical reference curves where applicable.

## Contents

- [Project scope](#project-scope)
- [System overview](#system-overview)
- [Representative results](#representative-results)
- [Selected BER data](#selected-ber-data)
- [Technical reference](#technical-reference)
- [Part 1 — Single-carrier modulation over AWGN](#part-1--single-carrier-modulation-over-awgn)
- [Part 2 — Rayleigh fading](#part-2--rayleigh-fading)
- [Part 3 — OFDM](#part-3--ofdm)
- [Part 4 — Error-control coding](#part-4--error-control-coding)
- [How to reproduce the results](#how-to-reproduce-the-results)
- [Repository layout](#repository-layout)

## Project scope

The repository is divided into four complementary parts:

| Part | Topic | Main study |
| --- | --- | --- |
| 1 | Single-carrier transmission over AWGN | BER performance of BPSK, QPSK, 8-PSK, 16-QAM, and BFSK |
| 2 | Rayleigh flat fading | BPSK, QPSK, and 16-QAM under multipath fading, including channel inversion/equalization |
| 3 | OFDM system | BPSK and 16-QAM OFDM over flat and frequency-selective channels, with optional repetition coding and interleaving |
| 4 | Error-control coding | Hamming and BCH-coded transmission compared with uncoded baselines |

## Key results

- BPSK and QPSK provide similar BER performance over AWGN when compared at the same `Eb/N0`.
- Higher-order modulation improves spectral efficiency at the cost of increased BER for a given `Eb/N0`.
- Rayleigh fading causes a significant performance loss compared with AWGN because of deep fades.
- OFDM supports frequency-selective channels by dividing the transmission across orthogonal subcarriers; coding improves robustness at moderate and high `Eb/N0` in the evaluated cases.
- Hamming and BCH coding reduce the information-bit error rate relative to uncoded transmission when their coding gain exceeds the associated rate penalty.

## System overview

The four studies build from a basic digital link toward a coded multicarrier wireless system:

```mermaid
flowchart LR
    A[Random information bits] --> B[Mapper / modulator]
    B --> C{Channel model}
    C -->|Part 1| D[AWGN]
    C -->|Part 2| E[Rayleigh fading]
    C -->|Part 3| F[OFDM: IFFT, CP, fading]
    C -->|Part 4| G[AWGN + coded transmission]
    D --> H[Detector]
    E --> I[Equalizer + detector]
    F --> J[FFT + equalizer + detector]
    G --> K[Decoder]
    H --> L[BER / constellation / PSD]
    I --> L
    J --> L
    K --> L
```

### OFDM signal chain

The OFDM implementation is documented with the generated system block diagram below. It shows the relationship between modulation, coding/interleaving, subcarrier processing, the channel, equalization, and demodulation.

![OFDM system block diagram](./Part3_OFDM_System/Plots/OFDM_System_Block_Diagram.svg)

## Representative results

The following figures are selected from the report outputs and provide a visual summary of the main comparisons.

### AWGN modulation comparison

![BER comparison for BPSK, QPSK, 8-PSK, and 16-QAM over AWGN](./Part1_SingleCarrier_AWGN/SVGs/BER%20vs%20EbNo%20over%20AWGN.svg)

The AWGN results show the expected trade-off between spectral efficiency and reliability: BPSK/QPSK achieve the lowest BER, while 8-PSK and 16-QAM require a higher `Eb/N0` for the same target error rate.

### Rayleigh fading comparison

![BPSK, QPSK, and 16-QAM comparison over Rayleigh fading](./Part2_Rayleigh_Fading/Plots/Comparison.svg)

![Representative Rayleigh fading constellation](./Part2_Rayleigh_Fading/Plots/16_QAM_Constellation.svg)

The Rayleigh comparison includes both simulated and theoretical curves. The constellation illustrates the spreading and rotation caused by fading before equalization.

### OFDM comparison

![Combined BPSK and 16-QAM OFDM comparison](./Part3_OFDM_System/Plots/Comparison_OFDM.svg)

The combined OFDM figure overlays flat and frequency-selective channels with uncoded and rate-1/5 coded cases. Solid curves represent BPSK; dashed curves represent 16-QAM.

### Error-control coding

![Hamming and BCH coding performance comparison](./Part4_Error_Control_Coding/Figures/Part_4_BCH_255_131_16QAM_QPSK.svg)

The coding study compares uncoded transmission with Hamming and BCH configurations and reports BER at the information-bit level after decoding.

## Selected BER data

The tables below reproduce representative rows from the stored simulation tables. Values are BER estimates; `0` means no errors were observed in the simulated sample at that operating point.

### BPSK OFDM

| `Eb/N0` (dB) | Flat, uncoded | Flat, rate 1/5 | Frequency-selective, uncoded | Frequency-selective, rate 1/5 |
| ---: | ---: | ---: | ---: | ---: |
| 0  | 1.463e-1 | 1.787e-1 | 1.460e-1 | 1.580e-1 |
| 10 | 2.442e-2 | 3.250e-2 | 2.333e-2 | 6.835e-3 |
| 20 | 3.049e-3 | 3.359e-3 | 2.536e-3 | 9.804e-6 |
| 30 | 1.533e-4 | 2.294e-4 | 2.383e-4 | 0 |

### 16-QAM OFDM

| `Eb/N0` (dB) | Flat, uncoded | Flat, rate 1/5 | Frequency-selective, uncoded | Frequency-selective, rate 1/5 |
| ---: | ---: | ---: | ---: | ---: |
| 0  | 1.956e-1 | 2.495e-1 | 1.972e-1 | 2.405e-1 |
| 10 | 4.219e-2 | 5.826e-2 | 4.236e-2 | 2.678e-2 |
| 20 | 4.798e-3 | 7.211e-3 | 4.900e-3 | 1.679e-4 |
| 30 | 6.325e-4 | 8.174e-4 | 5.096e-4 | 0 |

For the complete data series, see [`Part3_OFDM_System/tables.md`](./Part3_OFDM_System/tables.md) and [`Part1_SingleCarrier_AWGN/tables.md`](./Part1_SingleCarrier_AWGN/tables.md).

## Technical reference

### Notation

| Symbol | Meaning |
| --- | --- |
| `Eb/N0` | Energy per information bit divided by noise spectral density, reported in dB |
| `BER` | Bit-error rate: incorrectly detected information bits divided by transmitted information bits |
| `R = k/n` | Code rate for a block code with `k` information bits and `n` coded bits |
| `NFFT` | Number of OFDM subcarriers / IFFT and FFT points |
| `CP` | Cyclic-prefix length appended before transmission |
| `h` | Complex Rayleigh channel coefficient or channel frequency response |

### Reference equations

The scripts use the following analytical references:

```text
AWGN BPSK/QPSK:       Pb = Q(sqrt(2 Eb/N0))
Rayleigh BPSK/QPSK:  Pb = 1/2 [1 - sqrt(gamma / (1 + gamma))]
Rayleigh 16-QAM:     Pb ≈ (3/4) · 1/2 [1 - sqrt(0.4 gamma / (1 + 0.4 gamma))]
```

where `gamma = Eb/N0` in linear scale and `Q(.)` is the Gaussian Q-function. The coded curves are generated either from the simulation itself or from an error-pattern approximation appropriate to the code under test.

### Performance interpretation

| Observation | Engineering interpretation |
| --- | --- |
| BER decreases as `Eb/N0` increases | More received energy is available relative to noise, so decisions become more reliable. |
| 16-QAM is above BPSK/QPSK at the same `Eb/N0` | 16-QAM packs more bits per symbol but has smaller decision-point separation. |
| Rayleigh curves are worse than AWGN curves | Random amplitude/phase fades create occasional deep fades that amplify decision errors. |
| Coding helps mainly at moderate/high `Eb/N0` | The decoder can correct errors when the number of channel errors remains within its correction capability. |
| A plotted BER of zero is not perfect communication | It means no error was observed in the finite Monte Carlo sample. |

## Part 1 — Single-carrier modulation over AWGN

### Objective

Establish baseline BER performance for common digital modulation schemes in an additive white Gaussian noise channel and compare Monte Carlo results with analytical theory.

### Modulations and implementation

| Modulation | Bits/symbol | Detector / mapping | Simulation sweep |
| --- | ---: | --- | --- |
| BPSK | 1 | Polar symbols `-1/+1`, zero-threshold detector | 0–10 dB, 1 dB step |
| QPSK | 2 | Two independent I/Q sign decisions | 0–10 dB, 1 dB step |
| 8-PSK | 3 | Gray-labelled phase constellation, nearest-point detector | 0–12 dB, 1 dB step |
| 16-QAM | 4 | Gray-labelled four-level I/Q decision | 0–14 dB, 1 dB step |
| Coherent BFSK | 1 | Two orthogonal branches, larger-correlator decision | 0–12 dB, 1 dB step |

![AWGN modulation constellations and BER outputs](./Part1_SingleCarrier_AWGN/SVGs/16QAM.svg)

The combined BER result is generated by [`AWGN_Modulations.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/AWGN_Modulations.m) after the individual modulation scripts have populated the shared result variables.

### Single-carrier transmitter/receiver flow

```mermaid
flowchart LR
    A[Random bits] --> B[Bit grouping]
    B --> C[Modulator / mapper]
    C --> D[AWGN channel]
    D --> E[Coherent detector]
    E --> F[Recovered bits]
    F --> G[BER against transmitted bits]
    C --> H[Constellation / PSD plot]
```

### Main files

| File | Purpose |
| --- | --- |
| [`BPSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/BPSK.m) | BPSK simulation and theory |
| [`QPSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/QPSK.m) | QPSK simulation and theory |
| [`M_8PSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/M_8PSK.m) | Gray-coded 8-PSK simulation |
| [`M_16QAM.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/M_16QAM.m) | Gray-coded 16-QAM simulation |
| [`BFSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/BFSK.m) | Coherent BFSK simulation and PSD-related study |
| [`AWGNChannel.prj`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/AWGNChannel.prj) | MATLAB project configuration |

## Part 2 — Rayleigh fading

### Objective

Extend the single-carrier link to a flat Rayleigh fading channel. The receiver assumes channel knowledge and applies channel inversion before carrier correlation, integration, and symbol decision.

### Receiver chain

```mermaid
flowchart LR
    A[Bits] --> B[Mapper]
    B --> C[Carrier modulation]
    C --> D[Complex Rayleigh channel h]
    D --> E[AWGN]
    E --> F[Channel inversion using h]
    F --> G[I/Q correlators]
    G --> H[Decision device]
    H --> I[BER and constellation]
```

### Simulation configuration

| Parameter | Value |
| --- | --- |
| Modulations | BPSK, QPSK, 16-QAM |
| `Eb` | 1 |
| `Eb/N0` sweep | 0:2:30 dB |
| Bits per operating point | 1,000,000 |
| Batch size | 100,000 bits |
| Constellation snapshot | 5,000 symbols at 15 dB for BPSK/QPSK; 20 dB for 16-QAM |
| Theory | Exact Rayleigh BPSK/QPSK; nearest-neighbour approximation for 16-QAM |

### Modulation mapping

| Scheme | Mapping used in the scripts |
| --- | --- |
| BPSK | `0 → -sqrt(Eb)`, `1 → +sqrt(Eb)` |
| QPSK | Gray I/Q mapping: `00, 01, 11, 10` around the four quadrants |
| 16-QAM | Gray levels `-3, -1, +1, +3` on each I/Q axis |

### Figures

| View | Figure |
| --- | --- |
| Combined BER | [`Comparison.svg`](./Part2_Rayleigh_Fading/Plots/Comparison.svg) |
| BPSK BER | [`BPSK_BER.svg`](./Part2_Rayleigh_Fading/Plots/BPSK_BER.svg) |
| QPSK BER | [`QPSK_BER.svg`](./Part2_Rayleigh_Fading/Plots/QPSK_BER.svg) |
| 16-QAM BER | [`16_QAM_BER.svg`](./Part2_Rayleigh_Fading/Plots/16_QAM_BER.svg) |
| Constellations | [`BPSK_Constellation.svg`](./Part2_Rayleigh_Fading/Plots/BPSK_Constellation.svg), [`QPSK_Constellation.svg`](./Part2_Rayleigh_Fading/Plots/QPSK_Constellation.svg), [`16_QAM_Constellation.svg`](./Part2_Rayleigh_Fading/Plots/16_QAM_Constellation.svg) |

## Part 3 — OFDM

### Objective

Evaluate a multicarrier system in flat and frequency-selective Rayleigh channels. OFDM converts the channel into parallel subcarrier channels, while the cyclic prefix prevents inter-symbol interference when the channel delay spread is within the prefix length.

### OFDM parameters

| Parameter | BPSK OFDM | 16-QAM OFDM |
| --- | ---: | ---: |
| IFFT/FFT size | 256 | 256 |
| Cyclic prefix | 32 samples (`NFFT/8`) | 32 samples (`NFFT/8`) |
| Coded bits per OFDM symbol | 256 | 1,024 |
| Interleaver | 16 × 16 | 32 × 32 |
| Coding option | Uncoded or repetition code, rate 1/5 | Uncoded or repetition code, rate 1/5 |
| `Eb/N0` sweep | 0:2:30 dB | 0:2:30 dB |
| Energy comparison | Information-bit `Eb/N0` scaling enabled | Information-bit `Eb/N0` scaling enabled |

### OFDM processing chain

```mermaid
flowchart LR
    A[Information bits] --> B{Rate 1/5 repetition encoder}
    B --> C[Block interleaver]
    C --> D[BPSK or 16-QAM mapper]
    D --> E[256-point IFFT]
    E --> F[Add 32-sample cyclic prefix]
    F --> G[Flat or frequency-selective Rayleigh + AWGN]
    G --> H[Remove cyclic prefix]
    H --> I[256-point FFT]
    I --> J[One-tap channel equalizer]
    J --> K[Demapper]
    K --> L[Deinterleaver]
    L --> M[Repetition decoder]
    M --> N[Information-bit BER]
```

### Channel and coding cases

| Case | Channel | Coding | Plot convention |
| --- | --- | --- | --- |
| 1 | Flat fading | None | Solid, circle/square/triangle/diamond markers |
| 2 | Flat fading | Rate 1/5 | Solid, coding case marker |
| 3 | Frequency-selective fading | None | Solid, frequency-selective marker |
| 4 | Frequency-selective fading | Rate 1/5 | Solid, coding case marker |

In the combined comparison plot, BPSK is shown with solid curves and 16-QAM with dashed curves. The stored tables contain all 16 operating points for each modulation and channel/coding case.

### Main files

| File | Purpose |
| --- | --- |
| [`ofdm_bpsk.m`](./Part3_OFDM_System/Matlab%20codes/BPSK/ofdm_bpsk.m) | BPSK OFDM simulation |
| [`ofdm_qam16.m`](./Part3_OFDM_System/Matlab%20codes/QAM16/ofdm_qam16.m) | 16-QAM OFDM simulation |
| [`compare_ofdm_all.m`](./Part3_OFDM_System/Matlab%20codes/Comparison/compare_ofdm_all.m) | Combined eight-case comparison |
| [`Main_Blocks`](./Part3_OFDM_System/Matlab%20codes/Main_Blocks/) | Reusable modulator, channel, equalizer, interleaver, and decoder blocks |
| [`tables.md`](./Part3_OFDM_System/tables.md) | Complete BER tables |

## Part 4 — Error-control coding

### Objective

Measure the benefit of forward error correction by comparing decoded information-bit BER with uncoded baselines. The simulations use hard decisions at the demodulator output and report BER after decoding.

### Codes evaluated

| Code | Parameters | Approximate rate | Study |
| --- | --- | ---: | --- |
| Hamming | `(7,4)` | 0.571 | BPSK over AWGN |
| Hamming | `(15,11)` | 0.733 | BPSK over AWGN |
| BCH | `(255,131)`, `t = 18` | 0.514 | QPSK and 16-QAM over AWGN |
| OFDM repetition | Rate 1/5 | 0.200 | BPSK and 16-QAM over Rayleigh OFDM channels |

### Coded-link flow

```mermaid
flowchart LR
    A[Information bits] --> B[Block encoder]
    B --> C[Modulator]
    C --> D[AWGN or fading channel]
    D --> E[Hard demodulator]
    E --> F[Block decoder]
    F --> G[Information-bit BER]
    C --> H[Uncoded reference]
    H --> G
```

### Main coding files and figures

| Item | Link |
| --- | --- |
| BPSK Hamming `(7,4)` | [`BPSK_7_4_Hamming_Code.m`](./Part4_Error_Control_Coding/Matlab%20codes/BPSK_7_4_Hamming_Code.m) |
| BPSK Hamming `(15,11)` | [`BPSK_15_11_Hamming_Code.m`](./Part4_Error_Control_Coding/Matlab%20codes/BPSK_15_11_Hamming_Code.m) |
| BCH `(255,131)` with QPSK/16-QAM | [`Part_4_16_QAM_255_131_Hamming_Code.m`](./Part4_Error_Control_Coding/Matlab%20codes/Part_4_16_QAM_255_131_Hamming_Code.m) |
| Hamming `(7,4)` figure | [`Part_4_BPSK_7_4_Hamming_Code.svg`](./Part4_Error_Control_Coding/Figures/Part_4_BPSK_7_4_Hamming_Code.svg) |
| Hamming `(15,11)` figure | [`Part_4_BPSK_15_11_Hamming_Code.svg`](./Part4_Error_Control_Coding/Figures/Part_4_BPSK_15_11_Hamming_Code.svg) |
| BCH figure | [`Part_4_BCH_255_131_16QAM_QPSK.svg`](./Part4_Error_Control_Coding/Figures/Part_4_BCH_255_131_16QAM_QPSK.svg) |

## How to reproduce the results

### Recommended execution order

1. Open MATLAB and set the current folder to this repository.
2. Run the individual scripts for the desired part from their own `Matlab Codes` directory.
3. For Part 2, run the BPSK, QPSK, and 16-QAM scripts before [`compare_all.m`](./Part2_Rayleigh_Fading/Matlab%20codes/Comparison/compare_all.m).
4. For Part 3, run [`ofdm_bpsk.m`](./Part3_OFDM_System/Matlab%20codes/BPSK/ofdm_bpsk.m) and [`ofdm_qam16.m`](./Part3_OFDM_System/Matlab%20codes/QAM16/ofdm_qam16.m) before [`compare_ofdm_all.m`](./Part3_OFDM_System/Matlab%20codes/Comparison/compare_ofdm_all.m).
5. Compare the regenerated figures with the checked-in outputs in the `Plots`, `SVGs`, and `Figures` folders.

### MATLAB requirements

- MATLAB with standard plotting and numerical functionality.
- Communications Toolbox for `qfunc`, `encode`, `decode`, `comm.BCHEncoder`, and `comm.BCHDecoder`.
- Sufficient memory and runtime for the Monte Carlo simulations. Several scripts process millions of bits; reduce `N`, `Nbits_total`, `N_batch`, or loop counts for a quick test run.

### Reproducibility and runtime notes

- Part 2 and Part 3 explicitly set random seeds with `rng`, while some Part 1 and Part 4 scripts use MATLAB's current random state.
- The simulations use Monte Carlo estimation, so regenerated curves may differ slightly unless the seed and all parameters are unchanged.
- Comparison scripts load `.mat` files generated by the preceding simulation scripts; run them from the expected directory or use the scripts' `fullfile` paths.
- The rate-1/5 OFDM cases use fair information-bit energy scaling: the coded-bit energy is reduced so that comparisons use the same information-bit `Eb/N0`.

## Repository layout

```text
.
├── Part1_SingleCarrier_AWGN/       # Single-carrier modulation over AWGN
│   ├── Matlab Codes/                # MATLAB scripts and project files
│   ├── SVGs/                        # Generated figures
│   ├── PDFs/                        # Exported plots
│   └── tables.md                    # BER data
├── Part2_Rayleigh_Fading/          # Flat Rayleigh fading simulations
│   ├── Matlab codes/                # Channel, mapper, detector, and comparison scripts
│   └── Plots/                       # Constellations and BER curves
├── Part3_OFDM_System/               # OFDM transmitter/channel/receiver simulations
│   ├── Matlab codes/                # OFDM blocks and modulation-specific scripts
│   ├── Plots/                       # BER plots and system block diagram
│   └── tables.md                    # OFDM BER data
├── Part4_Error_Control_Coding/      # Hamming and BCH coding experiments
│   ├── Matlab codes/                # Coding simulations
│   └── Figures/                     # Exported performance figures
├── Report & Presentation/           # Final reports and presentation material
├── T.A Submitted/                   # Submitted project package
├── Digital_Com_Parts.zip            # Packaged project archive
└── LICENSE
```

## Requirements

- MATLAB (a recent release is recommended).
- Communications Toolbox for functions such as `qfunc` and `encode`/`decode` used by the coding simulations.
- MATLAB figures can be exported to SVG, PNG, or PDF using the scripts or standard MATLAB figure tools.

## Getting started

1. Clone or download the repository.
2. Open MATLAB and set the current folder to the relevant part's `Matlab Codes` directory.
3. Run the individual modulation/channel scripts first to generate their result variables or `.mat` files.
4. Run the comparison script for that part to generate the combined BER plots.

### Part 1: AWGN simulations

Open [`Part1_SingleCarrier_AWGN/Matlab Codes`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/) and run the desired modulation script, such as [`AWGN_Modulations.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/AWGN_Modulations.m), [`BPSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/BPSK.m), [`QPSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/QPSK.m), [`M_8PSK.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/M_8PSK.m), or [`M_16QAM.m`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/M_16QAM.m).

The scripts plot simulated BER curves alongside theoretical references. The AWGN project file is [`AWGNChannel.prj`](./Part1_SingleCarrier_AWGN/Matlab%20Codes/AWGNChannel.prj).

### Part 2: Rayleigh fading

From [`Part2_Rayleigh_Fading/Matlab codes`](./Part2_Rayleigh_Fading/Matlab%20codes/), run the BPSK, QPSK, and 16-QAM simulations in their respective folders. Each simulation saves a result file. Then run [`compare_all.m`](./Part2_Rayleigh_Fading/Matlab%20codes/Comparison/compare_all.m) to overlay the simulated and theoretical BER curves.

### Part 3: OFDM

Run [`ofdm_bpsk.m`](./Part3_OFDM_System/Matlab%20codes/BPSK/ofdm_bpsk.m) and [`ofdm_qam16.m`](./Part3_OFDM_System/Matlab%20codes/QAM16/ofdm_qam16.m) first. These scripts generate the result files consumed by [`compare_ofdm_all.m`](./Part3_OFDM_System/Matlab%20codes/Comparison/compare_ofdm_all.m).

The OFDM implementation is assembled from reusable blocks for modulation, demodulation, channel modeling, equalization, repetition coding, interleaving, and deinterleaving. A visual overview is available in [`OFDM_System_Block_Diagram.svg`](./Part3_OFDM_System/Plots/OFDM_System_Block_Diagram.svg).

### Part 4: Error-control coding

Run the scripts in [`Part4_Error_Control_Coding/Matlab codes`](./Part4_Error_Control_Coding/Matlab%20codes/) to evaluate coded BPSK and 16-QAM systems. The simulations include Hamming ((7,4)), Hamming ((15,11)), and BCH ((255,131)) configurations, with generated figures stored in [`Figures`](./Part4_Error_Control_Coding/Figures/).

## Documentation and results

- [Final report and presentation materials](./Report%20%26%20Presentation/)
- [Part 1 BER tables](./Part1_SingleCarrier_AWGN/tables.md)
- [Part 3 OFDM BER tables](./Part3_OFDM_System/tables.md)
- [Part 2 plots](./Part2_Rayleigh_Fading/Plots/)
- [Part 3 plots and block diagram](./Part3_OFDM_System/Plots/)
- [Part 4 coding figures](./Part4_Error_Control_Coding/Figures/)
- [Submitted deliverables](./T.A%20Submitted/)

## Reproducibility notes

- Run scripts from the directory they expect, or update MATLAB's path with `addpath` before execution.
- Comparison scripts depend on result files generated by the corresponding simulation scripts.
- Random bit streams are used in the simulations. Results can vary between runs unless a fixed random seed is added with MATLAB's `rng` function.
- Existing `.mat` files and exported plots are retained as reference outputs; regenerated results may differ slightly because of Monte Carlo randomness.

## License

This project is distributed under the terms of the [MIT License](./LICENSE).
