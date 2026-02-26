
global nlGlob

fig = gcf;
colormap(fig,gray(256))
for i = 1:4
    p(i) = subplot(2,2,i,'parent',fig);
end

c = nlGlob.fSize/2;
e = exp(1);

eField = randn(nlGlob.fSize);
[m,n] = size(eField);

%%Make distance field
D = zeros(m,n);
[y x] = find(D+1);
dists = sqrt((y-c).^2+(x-c).^2);
D(:) = dists;

sigs = [1 10 50 400];
sigs2 = [10 50 500 5000];
threshs = [.5 .5 0 0 ];
clear Fs
Fs.sigs = sigs;
for i = 1:length(sigs)
    eField = randn(nlGlob.fSize);

    Fs.kern{i} = e.^(-D.^2/(2*sigs(i)^2));
    Fs.kf{i} = fft2(Fs.kern{i});
    Fs.kf{i} = real(Fs.kf{i});
    Fs.kern2{i} = e.^(-D.^2/(2*sigs2(i)^2));
    Fs.kf2{i} = fft2(Fs.kern2{i});
    Fs.kf2{i} = real(Fs.kf2{i});

    eD = ifft2(eField .* Fs.kf2{i});
    eD = real(eD);
    eD = eD-mean(eD(:));
    eD = eD/std(eD(:));
    % eD = eD-threshs(i);
    % eD(eD<0) = 0;

    eFD = (eField) .* (eD);
    eFDF = fft2(eFD);

    eF2 = ifft2(eFDF .* Fs.kf{i});
    %eF2 = abs(eF2);
    eF2 = eF2-mean(eF2(:));
    eF2 = eF2/std(eF2(:));
    eF2(eF2<0) = 0;

    Fs.eF{i} = abs(eF2);

    image(p(i),Fs.eF{i}*50)
    %image(p(i),Fs.kern{i}*30+100)
    pause(.1)

end


%%
if 0
    p = subplot(1,1,1,'parent',fig);
    amps = [1 10  100   400   ];
    eFields = zeros(nlGlob.fSize);
    for i = 1:length(amps)
        eFields = eFields + (Fs.eF{i}) * amps(i);
        image(p,eFields*256/max(eFields(:)))
        pause(.01)
    end

    colFields = eFields * 256/max(eFields(:));
    % s = surf(p(2),eFields)
    % s.CData = eFields;
end