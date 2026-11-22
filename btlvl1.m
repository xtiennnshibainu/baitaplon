function out = tinhElectron(r0Input, v0Input, EInput, nPeriods)

% A. KIEM TRA DU LIEU DAU VAO
validateattributes(r0Input, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

validateattributes(v0Input, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

validateattributes(EInput, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

validateattributes(nPeriods, {'numeric'}, ...
    {'real', 'finite', 'scalar', 'positive'});

% B. HANG SO VA CAC VECTO COT SYMBOLIC
q = -sym(1602176634) / sym(10)^28;
m = sym(91093837) / sym(10)^38;

B = sym([0; 0; 1]);

r0 = sym(r0Input(:));
v0 = sym(v0Input(:));
E = sym(EInput(:));

% C. LAP HE PHUONG TRINH VI PHAN
syms t real
syms vx(t) vy(t) vz(t)

vUnknown = [vx(t); vy(t); vz(t)];

Funknown = q * (E + cross(vUnknown, B));

eqns = diff(vUnknown, t) == Funknown / m;

conds = [vx(0) == v0(1);
    vy(0) == v0(2);
    vz(0) == v0(3)];

% D. MATLAB GIAI HE PHUONG TRINH VI PHAN
S = dsolve(eqns, conds);

vSym = simplify([S.vx; S.vy; S.vz]);

% E. TINH VI TRI, GIA TOC VA LUC
rSym = simplify(r0 + int(vSym, t, 0, t));

aSym = simplify(diff(vSym, t));

FSym = simplify(q * (E + cross(vSym, B)));

% F. KIEM TRA NGHIEM
checkODE = simplify(m * aSym - FSym);
checkRV = simplify(diff(rSym, t) - vSym);
checkR0 = simplify(subs(rSym, t, 0) - r0);
checkV0 = simplify(subs(vSym, t, 0) - v0);

check = [checkODE; checkRV; checkR0; checkV0];

passed = isAlways(check == 0, 'Unknown', 'error');

assert(all(passed(:)), ...
    'Nghiem khong thoa day du phuong trinh hoac dieu kien dau.');

% G. TAO CAC THOI DIEM KHAO SAT
omega = double(q * B(3) / m);

T = 2 * pi / abs(omega);

N = max(1001, ceil(200 * nPeriods) + 1);

tNum = linspace(0, nPeriods * T, N).';

% H. CHUYEN NGHIEM SYMBOLIC THANH DU LIEU SO
stateSym = [rSym; vSym; aSym; FSym];

dataNum = zeros(N, 12);

for j = 1:12
    evalFun = matlabFunction(stateSym(j), 'Vars', t);
    dataNum(:, j) = arrayfun(evalFun, tNum);
end

% I. DONG GOI KET QUA
out.t = tNum;

out.R = dataNum(:, 1:3);
out.V = dataNum(:, 4:6);
out.A = dataNum(:, 7:9);
out.F = dataNum(:, 10:12);

out.rSym = rSym;
out.vSym = vSym;
out.aSym = aSym;
out.FSym = FSym;

out.check = check;
out.T = T;
out.omega = omega;
out.tSym = t;
out.eqns = eqns;

% J. HIEN THI BAN TOM TAT DE DOC
fprintf('\nKET QUA TINH CHUYEN DONG ELECTRON\n');

fprintf('\nDU LIEU DAU VAO\n');

fprintf('Vi tri dau [m]    : x = %.4g, y = %.4g, z = %.4g\n', ...
    double(r0));

fprintf('Van toc dau [m/s] : vx = %.4g, vy = %.4g, vz = %.4g\n', ...
    double(v0));

fprintf('Dien truong [V/m] : Ex = %.4g, Ey = %.4g, Ez = %.4g\n', ...
    double(E));

fprintf('Tu truong [T]    : Bx = %.4g, By = %.4g, Bz = %.4g\n', ...
    double(B));

fprintf('\nKHOANG KHAO SAT\n');
fprintf('Tu 0 den %.4f ps\n', out.t(end) * 1e12);

fprintf('\nKET QUA TAI THOI DIEM CUOI\n');

fprintf('Vi tri [micromet]: x = %.4f, y = %.4f, z = %.4f\n', ...
    out.R(end, :) * 1e6);

fprintf('Van toc [km/s]   : vx = %.4f, vy = %.4f, vz = %.4f\n', ...
    out.V(end, :) / 1e3);

fprintf('\nKIEM TRA NGHIEM\n');
fprintf('Dat cac kiem tra phuong trinh va dieu kien dau.\n');

end
