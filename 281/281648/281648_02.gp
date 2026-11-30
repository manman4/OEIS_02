a(n) = numerator(bernfrac(2*n)) % n;
\\ The conjecture is false: a(3330) = 3329; see Dev Singh's report in the links. I verified that among n <= 10000 other than 6, 10 and powers of 2, 3330 is the only solution.
for(n=1, 10000, if(n!=6 && n!=10 && n!=2^valuation(n,2), if(a(n)==n-1, print1(n,", "))));


