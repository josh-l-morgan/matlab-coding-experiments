
global nlGlob

fSize = 300;
sigRange = [5 100];

eField = randn(fSize);


sigs = 2.^[1:6];
clear Fs
Fs.sigs = sigs;
Fs.nFields = zeros(fSize,fSize,length(sigs));
for i = 1:length(sigs)
    eField = rand(nlGlob.fSize + Fs.sigs(i)*6);
    Fs.kern{i} = e.^(-D.^2/(2*sigs(i)^2));
    Fs.kern{i} = Fs.kern{i}/sum(Fs.kern{i}(:));
    eD = conv2(eField,Fs.kern{i},'same');
    eD = eD(Fs.sigs(i)*3+1:Fs.sigs(i)*3+fSize,Fs.sigs(i)*3+1:Fs.sigs(i)*3+fSize);
    Fs.nFields(:,:,i) = eD;
end
sFields = sum(Fs.nFields,3);
image(sFields * 256/max(sFields));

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