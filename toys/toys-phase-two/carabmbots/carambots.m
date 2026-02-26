%%
a = 1;
b = 1;
for i = 1: 10000
   r = b/a;
   c = a + b;
   a = b;
   b = c;
   sprintf('%1.20d',r) 
   i, pause
end