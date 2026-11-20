# Tutorial 2 of 3: Selecting data. Scratch work, not turned in.
# https://juliadatacubes.github.io/YAXArrays.jl/dev/UserGuide/select.html
# Also read the DimensionalData docs on Dimensions and Selectors:
# https://rafaqz.github.io/DimensionalData.jl/stable/selectors
# Run lines with Shift+Enter in VS Code (sends them to the Julia REPL).

using Pkg
Pkg.activate(@__DIR__)   # use this lab's packages

using YAXArrays
using NetCDF               # lets YAXArrays read .nc files
using Downloads: download

# ---------------------------------------------------------------------------
# Open an example dataset: monthly sea surface temperature, 2001-2002.
# Saved in data/ so it is downloaded only once (the lab's change to the tutorial).
# ---------------------------------------------------------------------------
url = "https://archive.unidata.ucar.edu/software/netcdf/examples/tos_O1_2001-2002.nc"
mkpath(joinpath(@__DIR__, "data"))
path = joinpath(@__DIR__, "data", "example.nc")
isfile(path) || download(url, path)

ds = open_dataset(path)    # a Dataset: one or more variables sharing axes

# ---------------------------------------------------------------------------
# Select a YAXArray (one variable) from the Dataset
# ---------------------------------------------------------------------------
tos = ds.tos               # sea surface temperature, lon x lat x time
tos = ds.cubes[:tos]       # same thing, another way to write it

# ---------------------------------------------------------------------------
# Select elements
# ---------------------------------------------------------------------------
# By position: the 1st lon and 1st lat -> a 24-month time series
tos[lon=1, lat=1]

# By value: At() matches the tick value itself, not its position
tos[lon=At(1), lat=At(-79.5)]

# Time ticks use a 360-day model calendar (every month has 30 days),
# so the date has to be built as that type.
using CFTime
time1 = DateTime360Day(2001, 01, 16)
tos[time=At(time1)]        # one map: lon x lat at that month

# ---------------------------------------------------------------------------
# Select ranges
# ---------------------------------------------------------------------------
tos[lon=1:10, lat=1:10]                        # by position: first 10 of each
tos[lon=At(1.0:2:19), lat=At(-79.5:1:-70.5)]   # by value: these exact ticks
tos[lon=At(1:10; atol=1)]                      # by value, within +-1 of each

# ---------------------------------------------------------------------------
# Closed and open intervals
# ---------------------------------------------------------------------------
tos[lon=90 .. 180]         # every lon from 90 to 180, ends included (recommended)

using IntervalSets
tos[lon=OpenInterval(90, 180)]              # ends excluded
tos[lon=ClosedInterval(90, 180)]            # ends included, same as 90 .. 180
tos[lon=Interval{:open,:closed}(90, 180)]   # exclude 90, include 180
tos[lon=Interval{:closed,:open}(90, 180)]   # include 90, exclude 180
# (All four give the same result here because lon ticks are odd numbers,
#  so neither 90 nor 180 is actually a tick.)

# ---------------------------------------------------------------------------
# Get a dimension's values (tick labels)
# ---------------------------------------------------------------------------
collect(tos.lat)           # all latitude values
lookup(tos, :lon)          # longitude lookup: 1.0:2.0:359.0
tos.lon.val                # same thing

# Try: tos[lon=Near(100.3)]  -> the closest lon tick to 100.3
