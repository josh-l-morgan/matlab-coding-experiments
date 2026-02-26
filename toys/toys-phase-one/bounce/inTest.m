
'start'
T=zeros(100,1)
for i=1:100
    T(i,1)=(expm^(-i))/i
end
plot(T)
'stop'