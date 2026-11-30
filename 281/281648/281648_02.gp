a(n) = numerator(bernfrac(2*n)) % n;

for(n=1, 10000, if(n!=6 && n!=10 && n!=2^valuation(n,2), if(a(n)==n-1, print1(n,", "))));


