# ticket: t260

cimport cython

def floor_div_float(double a, double b):
    """
    >>> floor_div_float(2, 1.5)
    1.0
    >>> floor_div_float(2, -1.5)
    -2.0
    >>> floor_div_float(-2.3, 1.5)
    -2.0
    >>> floor_div_float(1e10, 1e-10) == 1e20
    True
    """
    return a // b


def test_against_python(values):
    """
    >>> inf, nan = float("inf"), float("nan")
    >>> test_against_python([
    ...     0.0, 0.1, 0.2, 0.25, 0.3, 0.5, 0.7, 1.0, 1.5, 3.0, 6.0, 7.5, 10.0,
    ...     1e-300, 1e-10, 1e10, 1e300, 5e-324, inf, nan])
    """
    cdef double a, b
    for pya in values:
        for pyb in values:
            if not pyb:
                continue
            for x, y in [(pya, pyb), (-pya, pyb), (pya, -pyb), (-pya, -pyb)]:
                a, b = x, y
                result, expected = a // b, x // y
                assert repr(result) == repr(expected), f"{x} // {y}: {result} != {expected}"
                a //= b
                assert repr(a) == repr(expected), f"{x} //= {y}: {a} != {expected}"


def floor_div_types(float a, float b, long double c, long double d, int i):
    """
    >>> floor_div_types(1.0, 0.25, 1.0, 0.25, 3)
    (4.0, 4.0, 12.0, 0.0)
    >>> floor_div_types(-5.0, float("inf"), -5.0, float("inf"), -3)
    (-1.0, -1.0, -1.0, nan)
    >>> floor_div_types(6.0, 0.1, 6.0, 0.5, 6)
    (59.0, 12.0, 59.0, 1.0)
    """
    return a // b, c // d, i // b, a // i if i > 4 else b // i


def floor_div_constant(double a):
    """
    >>> floor_div_constant(1.0)
    (9.0, 1.0)
    >>> floor_div_constant(-0.3)
    (-3.0, -4.0)
    """
    return a // 0.1, 1.0 // a


def floor_div_nogil(double a, double b):
    """
    >>> floor_div_nogil(1.0, 0.1)
    9.0
    >>> floor_div_nogil(1.0, 0.0)
    Traceback (most recent call last):
    ZeroDivisionError: float division
    """
    cdef double result
    with nogil:
        result = a // b
    return result


@cython.cdivision(True)
def floor_div_cdivision(double a, double b):
    """
    >>> floor_div_cdivision(2, -1.5)
    -2.0
    >>> floor_div_cdivision(1.0, 0.1)
    10.0
    """
    return a // b
