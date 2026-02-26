%%

load gong.mat;


%%
toneSpeed = 300000;
for i = 1:10
sound(y, toneSpeed);
end

%%

for i = 1:1000
    i
y = sin([1:1000]* (1+i/100));

sound(y,Fs)
end