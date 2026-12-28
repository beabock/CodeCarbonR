# Check whether codecarbon is installed and importable

Check whether codecarbon is installed and importable

## Usage

``` r
carbon_tracker_ready()
```

## Value

`TRUE` if codecarbon can be imported, `FALSE` otherwise (including when
no Python interpreter can be found at all).

## Examples

``` r
# \donttest{
# On a machine with no Python set up, this can take several seconds
# before it returns FALSE.
carbon_tracker_ready()
#> [1] FALSE
# }
```
