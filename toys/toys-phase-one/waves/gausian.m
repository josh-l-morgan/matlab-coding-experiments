%{
T=[0 0 0 1 0 0 0;
    0 0 1 2 1 0 0; 
    0 1 2 3 2 1 0; 
    1 2 3 4 3 2 1; 
    0 1 2 3 2 1 0;
    0 0 1 2 1 0 0;
    0 0 0 10 0 0 0]

a=sum(T)
b=sum(T,2)
c=a+b'
%}


X=[1:10]
X=[X;X;X;X;X;X;X;X;X;X]
Y=X'
meanx=5*
meany=5*ones(10,10)
sigma=1
Z=(1/(sigma*sqrt(2*pi)))*exp(-1*((X-5*ones(10,10)).^2 + (Y-5*ones(10,10)).^2)/(2*sigma^2))


clf
mesh(Z)
surf(Z)