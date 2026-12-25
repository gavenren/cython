# mode: run
# tag: stringformat

from __future__ import unicode_literals


def ascii_format(a, int b, list c):
    """
    >>> print(ascii_format('x', 2, [1]))
    -'x'-2-[1]-
    """
    return '-%a-%a-%a-' % (a, b, c)


def repr_format(a, int b, list c):
    """
    >>> print(repr_format('x', 2, [1]))
    -'x'-2-[1]-
    """
    return '-%r-%r-%r-' % (a, b, c)


def str_format(a, int b, list c):
    """
    >>> print(str_format('x', 2, [1]))
    -x-2-[1]-
    """
    return '-%s-%s-%s-' % (a, b, c)


def mix_format(a, int b, list c):
    """
    >>> print(mix_format('x', 2, [1]))
    -x-2-[1]-
    """
    return '-%s-%r-%a-' % (a, b, c)


class PySubtype(unicode):
    def __rmod__(self, other):
        return f'PyRMOD({self}, {other})'


cdef class ExtSubtype(unicode):
    def __rmod__(self, other):
        return f'ExtRMOD({self}, {other})'


def subtypes():
    """
    >>> py, ext = subtypes()
    >>> print(py)
    PyRMOD(PySub, -%s-)
    >>> print(ext)
    ExtRMOD(ExtSub, -%s-)
    """
    return [
        '-%s-' % PySubtype("PySub"),
        '-%s-' % ExtSubtype("ExtSub"),
    ]


def format_int(value):
    """
    >>> print(format_int(5))
    5
    >>> print(format_int(5.0))
    5
    >>> format_int(u"xyz")  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...int...
    >>> format_int([])  # doctest: +ELLIPSIS
    Traceback (most recent call last):
    TypeError: ...int...
    """
    return "%d" % (value,)


def format_padded_strings(a, int b, bint c, double d):
    """
    >>> right, left, zero, space, precision = format_padded_strings('x', 2, True, 1.5)
    >>> print(right)
    |    x|    x|  'x'|  'x'|    2| True|  1.5|
    >>> print(left)
    |x    |x    |'x'  |'x'  |2    |True |1.5  |
    >>> print(zero)
    |    x|  'x'|    2| True|  1.5|2    |1    |
    >>> print(space)
    |x|'x'|2|True|1.5|
    >>> print(precision)
    |   He|He   |  'He|
    """
    return (
        '|%5s|%5s|%5r|%5a|%5s|%5s|%5s|' % (a, str(a), a, a, b, c, d),
        '|%-5s|%-5s|%-5r|%-5a|%-5s|%-5s|%-5s|' % (a, str(a), a, a, b, c, d),
        '|%05s|%05r|%05s|%05s|%05s|%-05d|%-05d|' % (a, a, b, c, d, b, c),
        '|% s|% r|% s|% s|% s|' % (a, a, b, c, d),
        '|%5.2s|%-5.2s|%5.3r|' % ('Hello', 'Hello', 'Hello'),
    )


def format_constants():
    """
    >>> for s in format_constants(): print(s)
    1-0-1-True-False
    | True| True|1    |True |
    | None|  1.5| (1,)|None |
    b'abc'-b'abc'|  b'abc'|b'abc'  |
    """
    return [
        '%d-%d-%x-%s-%r' % (True, False, True, True, False),
        '|%5s|%5r|%-5d|%-5s|' % (True, True, True, True),
        '|%5s|%5s|%5s|%-5s|' % (None, 1.5, (1,), None),
        '%s-%r|%8s|%-8s|' % (b'abc', b'abc', b'abc', b'abc'),
    ]
