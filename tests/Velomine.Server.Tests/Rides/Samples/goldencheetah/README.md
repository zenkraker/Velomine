# GoldenCheetah OpenData samples

Real rides from [GoldenCheetah OpenData](https://osf.io/6hfpz/) ([CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)),
gzipped and otherwise as published (`secs,km,power,hr,cad,alt`), named by athlete and the original file. The demo's
rides (`src/Velomine.Server/Features/Demo/Rides`) are the rest of the set; these are kept for what real sensors do:

| File | What it shows |
|------|---------------|
| `fead7df2-2016_03_14_15_14_09.csv.gz` | The same ride as the demo's `1-2016_03_14_15_13_58`, recorded by a second device started 11 s later |
| `9e46e144-2017_05_20_15_52_34.csv.gz` | A heart-rate strap reading 214–254 bpm for most of the ride |
| `9e46e144-2017_07_09_17_20_06.csv.gz` | A heart-rate strap reading up to 248 bpm in the first two minutes |

`goldencheetah-metrics.csv` is what GoldenCheetah worked out for each demo ride, from the athlete's OpenData summary:
average and normalized power, distance, average heart rate and the best 1, 5 and 20 minutes.
