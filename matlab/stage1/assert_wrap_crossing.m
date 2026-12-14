function [ok, msg] = assert_wrap_crossing(pkg, out, phase)
%ASSERT_WRAP_CROSSING  Check w(n*) ~= w(n*−1) at a reported wrap threshold.
ok = true;
msg = '';
if ~out.found || out.n < 1
    ok = false;
    msg = 'invalid crossing (not found or n<1)';
    return;
end
topo = nbr6_pbc_build(pkg.L);
w_hi = wrap_at_n(pkg, out.n, phase, topo);
w_lo = wrap_at_n(pkg, out.n - 1, phase, topo);
if w_hi == w_lo
    ok = false;
    msg = sprintf('w(n*=%d)=%d equals w(n*-1)=%d for phase %s', out.n, w_hi, w_lo, phase);
end
end