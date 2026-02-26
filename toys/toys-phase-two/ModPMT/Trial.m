

maxFlor = 5;
for f = 1:maxFlor
fluors = f;



reps = 5;

for r = 1:reps

    subplot(maxFlor,reps,(f-1)*reps+r)


colormap gray(150)
fsize=21;
Excite=zeros(fsize);
Excite(11,11)=1;

Excite=imfilter(Excite,fspecial('gaussian',21,2.5));
Excite=Excite*100/max(Excite(:));
image(Excite)

Kal = 3;
for i = 1:Kal
    sig = zeros(fsize);
    for f = 1 : fluors
        ProbE = rand(fsize)*100;
        sig = sig + (ProbE<Excite).*(abs(randn(fsize)+1)*5*r);
    end

    ShotNoise = (abs(randn(fsize)).^3)*3;
    image(ShotNoise)
    hist(ShotNoise(:),1:1:100)

    ENoise = randn(fsize)*20;
    image(ENoise+100)


    Ir(:,:,i) =sig+ShotNoise+ENoise;

end
I = mean(Ir,3);
I = I*150/max(I(:));
image(I)
end

end