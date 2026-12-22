Example setups to start from. Change any field.

Processor CPU model (searches CodeCarbon's list of 4,900+ CPUs)

Rated power, TDP (W)

Number of CPUs (sockets)

How hard is it working? Not sure: use half of TDP (CodeCarbon's constant
mode) I know the average CPU load

Average CPU load: %

Memory

RAM (GB)

ARM chip, such as Apple silicon

GPUs

GPU model

Number of GPUs

Rated power per GPU (W)

Average GPU load: % assumption

Runtime

Hours

Times run

Count reruns, parameter sweeps and cross-validation folds in "times
run".

Where it runs Country or cloud region Data center overhead, PUE 1.0: no
overhead counted (CodeCarbon's default, fine for a laptop) 1.54:
industry average data center (Uptime Institute, 2025) Enter my
facility's PUE

PUE

0

kWh of electricity

0

CO2 equivalent

### The same job on other grids

National averages from CodeCarbon's data. Where it runs can matter as
much as how long it runs.

## How the estimate works

emissions = (CPU + RAM + GPU power) × hours × PUE × carbon intensity

### CPU

Power comes from the chip's rated TDP in CodeCarbon's CPU table. Without
a measured load, CodeCarbon assumes half of TDP. With a load, it uses
its whole-machine curve: TDP × (0.1 + 0.9 × load³), so an idle CPU still
draws 10% of TDP. If a CPU isn't in the table, CodeCarbon falls back to
85 W.

### Memory

CodeCarbon guesses the number of memory sticks (DIMMs) from total RAM,
then counts 5 W per stick on x86 and 1.5 W on ARM, with less per stick
past four, eight and sixteen. The floor is 10 W on x86 and 3 W on ARM.
CodeCarbon's docs note that the 5 W figure has no published source.

### GPU

CodeCarbon doesn't estimate GPUs: it reads real power from NVIDIA's NVML
or AMD's tools. Here, GPU power is the datasheet's maximum power times
the load you set, which is this page's own assumption. At 100% it's an
upper bound.

### Grid and overhead

Carbon intensity is the country's grid average from CodeCarbon's energy
mix file (Our World in Data, using Ember lifecycle figures), or Google
Cloud's published value for a region. CodeCarbon itself uses state or
province data in the US, Canada and a few other countries, so a real run
there may differ. PUE adds cooling and building overhead.

## Measure your own run instead

An estimate is a starting point. CodeCarbonR tracks the actual run from
R, reading hardware counters where the machine allows it, and tells you
whether it measured or estimated the CPU.

### Install and set up once

Copy

    install.packages("CodeCarbonR")
    library(CodeCarbonR)
    setup_carbon_tracker()

setup_carbon_tracker() installs Python's codecarbon in its own conda
environment, after asking.

### Track a block of code

Copy

    result <- with_emissions_tracked(
      {
        Sys.sleep(2)
        sum(1:1e7)
      },
      country_iso_code = "USA"
    )

    result
    result$result

### Track a longer workflow

Copy

    tracker <- carbon_tracker(country_iso_code = "USA")
    tracker$start()
    # ... code to measure ...
    tracker$stop()

Set country_iso_code every time: codecarbon otherwise falls back to a
world average without saying so. list_carbon_tracker_countries() lists
the codes.

Package: [CodeCarbonR
documentation](https://beabock.github.io/CodeCarbonR/) ·
[CRAN](https://doi.org/10.32614/CRAN.package.CodeCarbonR) ·
[GitHub](https://github.com/beabock/CodeCarbonR)

## Sources

1.  CodeCarbon methodology, latest docs: PUE default, CPU constant and
    load formulas, 85 W fallback, RAM rules, 475 g/kWh world default.
    [docs.codecarbon.io](https://docs.codecarbon.io/latest/explanation/methodology/)
2.  CodeCarbon 3.3.3 data files: cpu_power.csv (CPU TDPs),
    global_energy_mix.json (country carbon intensity, mostly 2025),
    cloud/impact.csv (Google Cloud regions). Read Dec 22, 2026.
    [github.com/mlco2/codecarbon](https://github.com/mlco2/codecarbon)
3.  NVIDIA datasheets for maximum GPU power:
    [A100](https://nvidia.com/content/dam/en-zz/Solutions/Data-Center/a100/pdf/nvidia-a100-datasheet-us-nvidia-1758950-r4-web.pdf),
    [H100](https://www.nvidia.com/en-us/data-center/h100/),
    [V100](https://images.nvidia.com/content/technologies/volta/pdf/tesla-volta-v100-datasheet-letter-fnl-web.pdf),
    [T4](https://nvidia.com/content/dam/en-zz/Solutions/Data-Center/tesla-t4/t4-tensor-core-product-brief.pdf),
    L4 (72 W, NVIDIA L4 datasheet).
4.  Uptime Institute Global Data Center Survey 2025: weighted average
    annual PUE of 1.54.
    [uptimeinstitute.com](https://datacenter.uptimeinstitute.com/rs/711-RIA-145/images/2025.Annual.Survey.Report.pdf?version=0)
5.  US EPA: a typical passenger vehicle emits about 400 g of CO2 per
    mile.
    [epa.gov](https://www.epa.gov/greenvehicles/greenhouse-gas-emissions-typical-passenger-vehicle)
6.  US EIA: an average US home used 10,791 kWh of electricity in 2022.
    [eia.gov](https://www.eia.gov/tools/FAQs/faq.php?id=97&t=3)
7.  Poore, J. and Nemecek, T. (2018). Reducing food's environmental
    impacts through producers and consumers. Science 360: 987 to 992.
    Mean lifecycle emissions per kg of food: beef from a beef herd 99.48
    kg CO2e, dark chocolate 46.65 kg CO2e. Footprints vary widely
    between farms, and beef from dairy herds averages 33.3 kg CO2e. Via
    [Our World in
    Data](https://ourworldindata.org/grapher/ghg-per-kg-poore).
8.  US EPA Greenhouse Gas Equivalencies Calculator: 12.4 g CO2 per
    smartphone charged.
    [epa.gov](https://www.epa.gov/energy/ghg-equivalencies-calculator-calculations-and-references)
9.  IEA: about 36 g CO2 per hour of streaming video, a 2019 global
    average that depends heavily on device, network and grid.
    [iea.org](https://www.iea.org/commentaries/the-carbon-footprint-of-streaming-video-fact-checking-the-headlines)
10. The 10 W LED bulb comparison is simple arithmetic for scale
    assumption
