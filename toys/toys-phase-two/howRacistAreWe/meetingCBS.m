clear all
N = 125;
pop = .01;
R = 100000;
observed =2;

for r = 1:R
   samp = rand(N,1);
   pass(r) = sum(samp<= pop);
    
end

hist(pass,0:1:N)
xlim([0 N])
P = mean(pass<=observed)