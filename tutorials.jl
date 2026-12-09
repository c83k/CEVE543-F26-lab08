# Scratch file for the Lab 8 tutorials. Not turned in.
# Run lines with Shift+Enter in VS Code (sends them to the Julia REPL).

using Pkg
Pkg.activate(@__DIR__)   # use this lab's packages

# ---------------------------------------------------------------------------
# 1. Getting started
#    https://juliadatacubes.github.io/YAXArrays.jl/dev/get_started.html
# ---------------------------------------------------------------------------
using YAXArrays, DimensionalData
using YAXArrays: YAXArrays as YAX   # short alias, so we can write YAX.time below

# A 2x3 array of random numbers. With no dimension info given,
# the axes get default names Dim_1 and Dim_2 with ticks 1,2,... .
a = YAXArray(rand(2, 3))

# A 4-D array: time x lon x lat x variable.
# Each dimension has a name and its tick values.
axlist = (
    YAX.time(range(1, 20, length=20)),      # 20 time steps
    lon(range(1, 10, length=10)),           # 10 longitudes
    lat(range(1, 5, length=15)),            # 15 latitudes
    Variables(["temperature", "precipitation"]),
)

data = rand(20, 10, 15, 2)    # sizes must match the axes, in the same order

props = Dict(                 # metadata: free-form notes stored with the array
    "origin" => "YAXArrays.jl example",
    "x" => "longitude",
    "y" => "latitude",
)

a2 = YAXArray(axlist, data, props)

# Select by name: the temperature variable, at the first time step.
# At("temperature") matches a tick value; time=1 is an index position.
# .data gives the plain 10x15 matrix underneath (lon x lat).
a2[Variables=At("temperature"), time=1].data

# Try these to explore:
# dims(a2)                    # list the dimensions
# lookup(a2, :lon)            # tick values along lon
# a2[lon=At(3.0)]             # one longitude, every other dim kept
# a2[lat=1 .. 2]              # a range of latitude values (`..` = interval)


# ---------------------------------------------------------------------------
# 2. Selecting data
#    https://juliadatacubes.github.io/YAXArrays.jl/dev/UserGuide/select.html
#    Replace `path = download(url, fname)` with:
#        mkpath("data"); path = joinpath("data", fname); isfile(path) || download(url, path)
# ---------------------------------------------------------------------------
using NetCDF, Downloads


# ---------------------------------------------------------------------------
# 3. Plotting maps
#    https://juliadatacubes.github.io/YAXArrays.jl/dev/tutorials/plottingmaps.html
#    Use CairoMakie instead of GLMakie:
#        using CairoMakie; using CairoMakie.GeometryBasics
# ---------------------------------------------------------------------------
using CairoMakie, GeoMakie


using YAXArrays
using YAXArrays: YAXArrays as YAX

a = YAXArray(rand(2,3))
