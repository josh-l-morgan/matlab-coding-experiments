
toobig=50;
feedback=1;
extc=4;

for totlength = 1: 400
ext(totlength)=extc-((totlength-toobig)/toobig)*feedback;
end
plot(ext)