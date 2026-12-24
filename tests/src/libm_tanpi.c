// Copyright (C) 2026 Darling Developers
//
// __tanpi: exact zeros, ones and poles at quarter turns (C23 F.10.1.6), NaN and
// FE_INVALID for infinities, and accuracy against long double, including next to
// the zeros and poles and for large arguments. Prints PASS, or the failures with
// a non-zero exit status.

#include <fenv.h>
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

extern double __tanpi(double);

static int failures;
static double worst;

static void same(double v, double want)
{
	double got = __tanpi(v);
	if (got != want || signbit(got) != signbit(want)) {
		printf("FAIL: tanpi(%.17g) = %.17g, expected %.17g\n", v, got, want);
		failures++;
	}
}

// The reference takes the fraction from fmodl (exact) and folds it, so that tanl
// only sees an argument below pi/4. Without a long double wider than double it is
// only good to about an ulp, which the bound allows for.
static long double reference(double v)
{
	const long double pi = 3.14159265358979323846264338327950288L;
	long double a = fmodl(v, 1.0L), sign = 1;
	if (a < 0) {
		a = -a;
		sign = -1;
	}
	if (a > 0.5L) {
		a = 1 - a;
		sign = -sign;
	}
	return sign * (a <= 0.25L ? tanl(pi * a) : 1 / tanl(pi * (0.5L - a)));
}

static void close_to(double v)
{
	double got = __tanpi(v);
	long double want = reference(v);
	int e;
	frexp((double)want, &e);
	double ulp = ldexp(1.0, (e - 53 < -1074) ? -1074 : e - 53);
	double error = (double)(fabsl(got - want) / ulp);
	if (error > worst)
		worst = error;
	if (error > 3.0) {
		printf("FAIL: tanpi(%.17g) = %.17g, %.2f ulp off\n", v, got, error);
		failures++;
	}
}

int main(void)
{
	// sign of zero: +0 for positive even and negative odd, -0 for the others
	same(0.0, 0.0);
	same(-0.0, -0.0);
	same(1.0, -0.0);
	same(-1.0, 0.0);
	same(2.0, 0.0);
	same(-2.0, -0.0);
	same(4503599627370497.0, -0.0);
	same(9007199254740992.0, 0.0);
	same(-1e300, -0.0);
	same(0.25, 1.0);
	same(-0.25, -1.0);
	same(0.75, -1.0);
	same(1.25, 1.0);
	same(-1.75, 1.0);
	same(1e15 + 0.25, 1.0);

	feclearexcept(FE_ALL_EXCEPT);
	same(0.5, INFINITY);
	if (!fetestexcept(FE_DIVBYZERO)) {
		printf("FAIL: a pole does not raise FE_DIVBYZERO\n");
		failures++;
	}
	same(-0.5, -INFINITY);
	same(1.5, -INFINITY);
	same(-1.5, INFINITY);
	same(2.5, INFINITY);
	same(4503599627370495.5, -INFINITY);
	fesetround(FE_DOWNWARD);
	same(0.5, INFINITY);
	same(-0.5, -INFINITY);
	fesetround(FE_TONEAREST);

	feclearexcept(FE_ALL_EXCEPT);
	if (!isnan(__tanpi(INFINITY)) || !fetestexcept(FE_INVALID) || !isnan(__tanpi(-INFINITY)) || !isnan(__tanpi(NAN))) {
		printf("FAIL: infinities and NaN\n");
		failures++;
	}

	// random finite bit patterns, then dense random values over a few periods
	uint64_t state = 0x9e3779b97f4a7c15u;
	for (int i = 0; i < 2000000; i++) {
		state ^= state << 13;
		state ^= state >> 7;
		state ^= state << 17;
		double any;
		memcpy(&any, &state, sizeof any);
		double near = (double)(int64_t)state * 0x1p-61;
		if (isfinite(any) && fmod(any, 0.5) != 0)
			close_to(any);
		close_to(near);
	}
	// next to zeros and poles
	for (int k = 3; k < 1000; k++) {
		close_to(ldexp(1.0, -k));
		if (k < 52) {
			close_to(1.0 - ldexp(1.0, -k));
			close_to(0.5 - ldexp(1.0, -k));
			close_to(-0.5 - ldexp(1.0, -k));
		}
	}

	printf("worst error %.3f ulp\n", worst);
	if (!failures)
		printf("PASS\n");
	return failures != 0;
}
