# mode: run
# tag: cascade, compare

def ints_and_objects():
    """
    >>> ints_and_objects()
    (0, 1, 0, 1, 1, 0)
    """
    cdef int int1=0, int2=0, int3=0, int4=0
    cdef int r1, r2, r3, r4, r5, r6
    cdef object obj1, obj2, obj3, obj4
    obj1 = 1
    obj2 = 2
    obj3 = 3
    obj4 = 4
    r1 = int1 < int2 < int3
    r2 = obj1 < obj2 < obj3
    r3 = int1 < int2 < obj3
    r4 = obj1 < 2 < 3
    r5 = obj1 < 2 < 3 < 4
    r6 = int1 < (int2 == int3) < int4
    return r1, r2, r3, r4, r5, r6


def const_cascade(x):
    """
    >>> const_cascade(2)
    (True, False, True, False, False, True, False)
    """
    return (
        0 <= 1,
        1 <= 0,
        1 <= 1 <= 2,
        1 <= 0 < 1,
        1 <= 1 <= 0,
        1 <= 1 <= x <= 2 <= 3 > x <= 2 <= 2,
        1 <= 1 <= x <= 1 <= 1 <= x <= 2,
    )

def eq_if_statement(a, b, c):
    """
    >>> eq_if_statement(1, 2, 3)
    False
    >>> eq_if_statement(2, 3, 4)
    False
    >>> eq_if_statement(1, 1, 2)
    False
    >>> eq_if_statement(1, "not an int", 2)
    False
    >>> eq_if_statement(2, 1, 1)
    False
    >>> eq_if_statement(1, 1, 1)
    True
    """
    if 1 == a == b == c:
        return True
    else:
        return False

def eq_if_statement_semi_optimized(a, int b, int c):
    """
    Some but not all of the cascade ends up optimized
    (probably not as much as should be). The test is mostly
    that it keeps the types consistent throughout

    >>> eq_if_statement_semi_optimized(1, 2, 3)
    False
    >>> eq_if_statement_semi_optimized(2, 3, 4)
    False
    >>> eq_if_statement_semi_optimized(1, 1, 2)
    False
    >>> eq_if_statement_semi_optimized("not an int", 1, 2)
    False
    >>> eq_if_statement_semi_optimized(2, 1, 1)
    False
    >>> eq_if_statement_semi_optimized(1, 1, 1)
    True
    """
    if 1 == a == b == c == 1:
        return True
    else:
        return False

def eq_if_statement_semi_optimized2(a, b, c):
    """
    Here only "b==c" fails to optimize

    >>> eq_if_statement_semi_optimized2(1, 2, 3)
    False
    >>> eq_if_statement_semi_optimized2(2, 3, 4)
    False
    >>> eq_if_statement_semi_optimized2(1, 1, 2)
    False
    >>> eq_if_statement_semi_optimized2(1, "not an int", 2)
    False
    >>> eq_if_statement_semi_optimized2(2, 1, 1)
    False
    >>> eq_if_statement_semi_optimized2(1, 1, 1)
    True
    """
    if 1 == a == 1 == b == c:
        return True
    else:
        return False


def string_comparison_then_c_value(str s, int i, double f):
    """
    >>> string_comparison_then_c_value("abc", 1, 1.0)
    (False, False, True, True, True)
    >>> string_comparison_then_c_value("xyz", 1, 1.0)
    (False, False, False, True, False)
    """
    # The first comparison uses an optimised string function,
    # the others must not use the C numbers as object pointers.
    return (
        "a" == s[:1] == 1,
        s[:1] == "a" == i,
        "a" == s[:1] != f,
        "a" in s in ("abc", i, "xyz") or s[0] in s != i,
        "a" in s != i == 1.0 != s,
    )


def string_comparison_then_c_value_if(str s, int i):
    """
    >>> string_comparison_then_c_value_if("abc", 1)
    2
    >>> string_comparison_then_c_value_if("xyz", 1)
    3
    """
    if "a" == s[:1] == i:
        return 1
    elif "a" == s[:1] != i:
        return 2
    return 3


def dict_contains_then_c_value(dict d, set s, int i):
    """
    >>> dict_contains_then_c_value({1: 2}, {1}, 1)
    (True, False, True, False)
    >>> dict_contains_then_c_value({}, set(), 1)
    (False, False, False, False)
    """
    return i in d != i, i in d == i, i in s != 5, i in s == 5


def number_comparison_then_contains(bytes b, str s, int i):
    """
    >>> number_comparison_then_contains(b"abc", "abc", 97)
    (True, True, True, False)
    >>> number_comparison_then_contains(b"xyz", "xyz", 97)
    (False, False, False, False)
    """
    return i == b[0] in b, "a" == s[0] in "a", 0 < b[0] in (1, 97), i == b[0] not in b


def number_comparison_then_contains_number(bytes b, int i):
    """
    >>> number_comparison_then_contains_number(b"abc", 5)
    False
    >>> number_comparison_then_contains_number(b"abc", 97)
    TypeError
    """
    try:
        return i == b[0] in i
    except TypeError:
        print("TypeError")
