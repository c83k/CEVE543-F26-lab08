# Tutorial 3 of 3: Plotting maps. Scratch work, not turned in.
# https://juliadatacubes.github.io/YAXArrays.jl/dev/tutorials/plottingmaps.html
# Run lines with Shift+Enter in VS Code (sends them to the Julia REPL).
#
# Changes from the tutorial page:
#   - CairoMakie instead of GLMakie (as the lab says)
#   - shading = NoShading instead of shading = false (newer Makie)
#   - the AlgebraOfGraphics part is optional; it is at the bottom

using Pkg
Pkg.activate(@__DIR__)   # use this lab's packages

using Zarr, YAXArrays, Dates
using DimensionalData
using CairoMakie, GeoMakie
using CairoMakie.GeometryBasics
CairoMakie.activate!()

# ---------------------------------------------------------------------------
# Open CMIP6 data straight from the cloud: MPI-ESM1-2-HR, SSP5-8.5,
# 3-hourly near-surface air temperature (tas). Nothing is downloaded yet:
# the data is read lazily, only when a piece of it is actually needed.
# ---------------------------------------------------------------------------
store = "gs://cmip6/CMIP6/ScenarioMIP/DKRZ/MPI-ESM1-2-HR/ssp585/r1i1p1f1/3hr/tas/gn/v20190710/"
g = open_dataset(zopen(store, consolidated=true))
c = g["tas"]

# One time step: Near() picks the closest time tick to this date.
# readcubedata downloads it into memory ONCE (about a minute), so the plots
# below reuse it instead of re-reading from the cloud each time.
ct1_slice = readcubedata(c[time=Near(Date("2015-01-01"))])

# Pull out the axis values and the numbers
lon_d = lookup(ct1_slice, :lon)
lat_d = lookup(ct1_slice, :lat)
data_d = ct1_slice.data[:, :]

# ---------------------------------------------------------------------------
# Heatmap: plain lon/lat grid
# ---------------------------------------------------------------------------
fig, ax, plt = heatmap(ct1_slice; colormap=:seaborn_icefire_gradient,
    axis=(; aspect=DataAspect()),
    figure=(; size=(1200, 600), fontsize=24))
fig

# ---------------------------------------------------------------------------
# Map projection with coastlines.
# Longitudes run 0..360; shift them to -180..180 so the map is centered
# on Greenwich, and rotate the data columns to match.
# ---------------------------------------------------------------------------
δlon = (lon_d[2] - lon_d[1]) / 2
nlon = lon_d .- 180 .+ δlon
ndata = circshift(data_d, (192, 1))   # 192 = half of the 384 lon points

fig = Figure(; size=(1200, 600))
ax = GeoAxis(fig[1, 1])                # default projection
surface!(ax, nlon, lat_d, ndata; colormap=:seaborn_icefire_gradient, shading=NoShading)
cl = lines!(ax, GeoMakie.coastlines(), color=:white, linewidth=0.85)
translate!(cl, 0, 0, 1000)             # draw coastlines on top of the surface
fig

# Mollweide projection: same plot, different `dest`
fig = Figure(; size=(1200, 600))
ax = GeoAxis(fig[1, 1]; dest="+proj=moll")
surface!(ax, nlon, lat_d, ndata; colormap=:seaborn_icefire_gradient, shading=NoShading)
cl = lines!(ax, GeoMakie.coastlines(), color=:white, linewidth=0.85)
translate!(cl, 0, 0, 1000)
fig

# ---------------------------------------------------------------------------
# 3D sphere: wrap the map onto a globe
# ---------------------------------------------------------------------------
ds = replace(ndata, missing => NaN)
sphere = uv_normal_mesh(Tesselation(Sphere(Point3f(0), 1), 128))

fig = Figure(backgroundcolor=:grey25, size=(500, 500))
ax = LScene(fig[1, 1], show_axis=false)
mesh!(ax, sphere; color=ds'[end:-1:1, :], shading=NoShading,
    colormap=:seaborn_icefire_gradient)
zoom!(ax.scene, cameracontrols(ax.scene), 0.5)
rotate!(ax.scene, 2.5)
fig

# ===========================================================================
# OPTIONAL: AlgebraOfGraphics (ggplot-style plotting). The lab says you can skip it.
# ===========================================================================
using AlgebraOfGraphics

dim_data = readcubedata(c[time=1])    # read the first time step into memory

tas_name = Symbol("Near-Surface Air Temperature")   # the column name AoG sees

data(dim_data) * mapping(:lon, :lat; color=tas_name) * visual(Scatter) |> draw

plt = data(dim_data) * mapping(:lon, :lat; color=tas_name)
draw(plt * visual(Scatter, marker=:rect), scales(Color=(; colormap=:plasma));
    axis=(width=600, height=400, limits=(0, 360, -90, 90)))

# Faceting: one small map per time step (7 three-hour steps on Jan 1, 2015)
dim_time = c[time=DateTime("2015-01-01") .. DateTime("2015-01-01T21:00:00")]
dim_time = readcubedata(dim_time)

plt = data(dim_time) * mapping(:lon, :lat; color=tas_name, layout=:time => nonnumeric)
draw(plt * visual(Scatter, marker=:rect), scales(Color=(; colormap=:magma));
    axis=(; limits=(0, 360, -90, 90)),
    figure=(; size=(900, 600)))

# Lines: tas against latitude, for longitudes 50-100
plt = data(dim_data[lon=50 .. 100]) * mapping(:lat, tas_name => "tas"; color=tas_name => "tas")
draw(plt * visual(Lines); figure=(; size=(650, 400)))

# ...one panel per longitude
plt = data(dim_data[lon=50 .. 59]) * mapping(:lat, tas_name => "tas";
    color=tas_name => "tas", layout=:lon => nonnumeric)
draw(plt * visual(Lines); figure=(; size=(650, 400)))

# Time series: a small box near the equator over 3 days
dim_series = c[time=DateTime("2015-01-01") .. DateTime("2015-01-04"),
    lon=150 .. 157, lat=0 .. 1] |> readcubedata

plt = data(dim_series) * mapping(:time, tas_name => "tas"; color=:lon => nonnumeric)
draw(plt * visual(ScatterLines), scales(Color=(; palette=:tableau_colorblind));
    figure=(; size=(800, 400)))

# Analysis: a smoothed trend line through the points
specs = data(dim_data[lat=50 .. 55]) * mapping(:lon, tas_name => "tas"; color=:lat => nonnumeric)
specs *= (smooth() + visual(Scatter))
draw(specs; figure=(; size=(700, 400)))
