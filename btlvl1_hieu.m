function out = tinhElectron(r0Input, v0Input, EInput, nPeriods)

%{ Dòng này định nghĩa hàm:
- Tên: tinhElectron.
- Bốn đầu vào: r0Input, v0Input, EInput, nPeriods.
- Một đầu ra: out.
Tên tệp phải là tinhElectron.m. %} 

% =============================================================================================== 
% A. KIEM TRA DU LIEU DAU VAO
% Kiểm tra r0Input, v0Input, EInput phải là dữ liệu số, thực, hữu hạn và là vectơ có đúng ba phần tử. 
validateattributes(r0Input, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

validateattributes(v0Input, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

validateattributes(EInput, {'numeric'}, ...
    {'real', 'finite', 'vector', 'numel', 3});

% Kiểm tra nPeriods phải là số thực hữu hạn, chỉ có một phần tử và lớn hơn 0. 
validateattributes(nPeriods, {'numeric'}, ...
    {'real', 'finite', 'scalar', 'positive'});

%{ Giới hạn của khối A: nó kiểm tra cấu trúc dữ liệu, không tự kiểm tra mọi điều kiện vật lý. 
Chẳng hạn nhập vận tốc lớn hơn tốc độ ánh sáng vẫn có thể qua khối A, nhưng nằm ngoài phạm vi mô hình hiện tại. %}

% =============================================================================================== 
% B. HANG SO VA CAC VECTO COT SYMBOLIC
% Cả hai được xây dựng từ các số nguyên symbolic, tránh đưa phép tính thập phân gần đúng vào ngay từ đầu. 
q = -sym(1602176634) / sym(10)^28;
m = sym(91093837) / sym(10)^38;

% Từ trường được giữ theo đề, không nằm trong danh sách đầu vào của hàm. 
B = sym([0; 0; 1]);

r0 = sym(r0Input(:));
v0 = sym(v0Input(:));
E = sym(EInput(:));

%{ Mỗi dòng thực hiện:
1. (:) chuyển dữ liệu thành vectơ cột.
2. sym chuyển sang biểu diễn symbolic. 
Ba dòng lệnh này có nhiệm vụ chuẩn hóa dữ liệu đầu vào trước khi đưa vào giải phương trình. Cụ thể, mỗi dòng thực hiện hai bước từ trong ra ngoài: 
đầu tiên, ký hiệu hai chấm trong ngoặc (:) giúp ép các tọa độ vị trí, vận tốc và điện trường về cùng một dạng vectơ cột dọc thống nhất—tức là dù người dùng nhập 
số theo hàng ngang hay cột dọc thì máy đều xếp thẳng thành cột để cộng trừ khớp với vectơ từ trường B đã khai báo theo cột ở trên. 
Tiếp theo, hàm sym bên ngoài sẽ chuyển các con số nhập vào sang dạng ký hiệu toán học chính xác thay vì số thập phân gần đúng, 
giúp đồng bộ với các hằng số q và m, từ đó đảm bảo quá trình giải phương trình vi phân và kiểm tra nghiệm phía sau không bị lệch do sai số làm tròn. %}

% =============================================================================================== 
% C. LAP HE PHUONG TRINH VI PHAN
% Khai báo biến thời gian symbolic t, lấy giá trị thực. 
%{ syms: Lệnh khai báo biến ký hiệu (tạo ra biến có kiểu dữ liệu sym để tính toán đại số theo công thức, thay vì gán một con số cụ thể).
t: Tên của biến, đại diện cho đại lượng thời gian.
real: Điều kiện cho biến t, t phải là số thực (nếu ghi syms t thôi thì MATLAB hiểu t có thể là số phức) %} 
syms t real

% Khai báo ba hàm vận tốc chưa biết (chưa phải nghiệm). 
syms vx(t) vy(t) vz(t)

% Ghép 3 hàm thành vector. 
vUnknown = [vx(t); vy(t); vz(t)];

%{ Diễn tả lực: 
- cross(vUnknown,B) là tích có hướng của vecv và vecB. 
- q*E là lực điện.
- q*cross(...) là lực từ.
- Không được đổi thứ tự hai đối số của cross, vì tích có hướng của vecv và vecB = -(tích có hướng của vecB và vecc). 
%}

Funknown = q * (E + cross(vUnknown, B));

% Đây là dòng lập phương trình vi phân: dv/dt = F/m 
% Hệ có ba phương trình cấp một vì các hàm chưa biết là ba thành phần vận tốc và chỉ xuất hiện đạo hàm cấp một của chúng.
eqns = diff(vUnknown, t) == Funknown / m;

conds = [vx(0) == v0(1);
    vy(0) == v0(2);
    vz(0) == v0(3)];

%{ Hai đoạn lệnh này dùng để thiết lập bài toán toán học trước khi đưa cho MATLAB giải ở bước sau. 
Đầu tiên, dòng eqns chính là bước viết lại định luật II Newton (a = F/m) dưới dạng phương trình vi phân: hàm diff(vUnknown, t) lấy đạo hàm của vận tốc theo 
thời gian t để ra gia tốc, còn dấu bằng kép == đóng vai trò là dấu bằng của phương trình toán học; 
vì vận tốc và lực đều có 3 thành phần x, y, z nên chỉ một dòng này sẽ tự động tạo thành một hệ gồm 3 phương trình vi phân. 
Tiếp theo, biến conds dùng để khai báo điều kiện ban đầu tại thời điểm t = 0, gắn vận tốc lúc xuất phát trên ba trục phải đúng bằng ba giá trị trong 
vectơ v0 đã nhập—giúp MATLAB xác định được nghiệm cụ thể duy nhất của electron thay vì nghiệm tổng quát còn dính các hằng số tự do.

>> Tại sao đầu dòng dùng 1 dấu =, mà bên trong lại dùng 2 dấu ==?
1 dấu = là lệnh gán để lưu cả cụm công thức vào tên biến eqns và conds; còn 2 dấu == là dấu bằng toán học để báo cho MATLAB biết 
đây là một phương trình cần đi tìm ẩn số.

>> Tại sao điều kiện đầu conds chỉ có vận tốc v0 mà thiếu vị trí đầu r0?
Vì trong điện từ trường đều, lực tác dụng chỉ phụ thuộc vào vận tốc chứ không phụ thuộc vào vị trí, nên hệ phương trình này chỉ cần vận tốc đầu để 
giải ra công thức v(t). Còn vị trí đầu r0 sẽ được cộng thêm ở Khối E phía sau khi tích phân từ vận tốc ra tọa độ.

>> Dòng eqns này đã ra kết quả vận tốc chưa?
Chưa, hai biến eqns và conds ở đây mới chỉ là bước lập đề bài (thiết lập hệ phương trình và điều kiện đầu), phải xuống tới hàm dsolve ở 
khối tiếp theo thì MATLAB mới bắt đầu giải. 
%}


%{ Khai báo: 
vx(0) = v_x0 = v_0_1 --> giống như kiểu mấy cái y(0) = 1 để tìm hằng số C khi tính nguyên hàm vậy á
vy(0) = v_y0 = v_0_2
vz(0) = v_z0 = v_0_3

>> Vì sao chưa đưa vị trí đầu vào hệ này? 
Vì trong điện từ trường đều đang xét, phương trình vận tốc không phụ thuộc vị trí. 
Vị trí đầu được dùng khi tích phân ở khối E.
%}

% =============================================================================================== 
% D. MATLAB GIAI HE PHUONG TRINH VI PHAN
%{Đây là dòng cần chỉ đúng khi thầy hỏi: “Đoạn nào giải phương trình vi phân?”
- Đối số thứ nhất: hệ phương trình eqns.
- Đối số thứ hai: điều kiện đầu conds.
- Đầu ra: cấu trúc S chứa các nghiệm.
%}
S = dsolve(eqns, conds);
%{ 
eqns = ...: lập phương trình
S = dsolve(...): giải phương trình
%}

vSym = simplify([S.vx; S.vy; S.vz]);
%{
- S.vx: biểu thức nghiệm của vx(t).
- S.vy: biểu thức nghiệm của vy(t).
- S.vz: biểu thức nghiệm của vz(t).
- [...]: ghép thành vectơ.
- simplify: rút gọn.
vSym là biểu thức vận tốc đã biết theo t, khác với vUnknown trước khi giải.
%}

%{ 
Simplify là hàm rút gọn biểu thức đại số có sẵn của MATLAB. 
Sở dĩ tụi em phải rút gọn vSym ngay tại đây dù chưa in ra màn hình là vì kết quả thô 
do dsolve giải ra thường rất dài và chứa nhiều cụm lượng giác hay số mũ phức chưa gom gọn. 
Việc làm sạch công thức vSym ngay bước này giúp phép tích phân tìm tọa độ ở Khối E chạy nhanh và chính xác hơn, 
đồng thời đảm bảo bước kiểm tra nghiệm check == 0 ở Khối F nhận diện đúng kết quả mà không báo lỗi oan, 
trước khi đóng gói công thức hoàn chỉnh vào biến đầu ra out.vSym.
%}

% =============================================================================================== 
% E. TINH VI TRI, GIA TOC VA LUC
rSym = simplify(r0 + int(vSym, t, 0, t));
%{ Cú pháp int(vSym,t,0,t) có nghĩa: 
- đối số vSym: Biểu thức cần tích phân
- t thứ nhất: Biến tích phân
- 0: cận dưới
- t cuối: cận trên
Trong cách viết toán, dùng \(\tau\) bên trong tích phân giúp phân biệt biến chạy và thời điểm xét.

Cộng r0 để bảo đảm: r(0) = r_0
%}

% Tính dv/dt 
aSym = simplify(diff(vSym, t));

%{ Tính lực theo nghiệm vận tốc vừa tìm.
biến Funknown: Lực chứa các hàm vận tốc chưa giải
biến FSym: Lực chứa biểu thức vận tốc đã giải
%}
FSym = simplify(q * (E + cross(vSym, B)));

% =============================================================================================== 
% F. KIEM TRA NGHIEM
checkODE = simplify(m * aSym - FSym); % Kiểm tra ĐL Newton: ma - F = 0

checkRV = simplify(diff(rSym, t) - vSym); % Kiểm tra: dr/dt - v(t) = 0 

checkR0 = simplify(subs(rSym, t, 0) - r0); 
% subs(rSym,t,0) thay (t=0) vào biểu thức vị trí. 
% Dòng này kiểm tra: r(0) - r_0 = 0

checkV0 = simplify(subs(vSym, t, 0) - v0); % Tương tự, kiểm tra v(0) - v_0 = 0

check = [checkODE; checkRV; checkR0; checkV0];
% Ghép bốn vectơ, mỗi vectơ có ba thành phần, thành cột 12 x 1.

passed = isAlways(check == 0, 'Unknown', 'error');
%{ Kiểm tra mỗi phần tử có luôn bằng 0 hay không.
- check == 0: tạo các điều kiện cần xét.
- 'Unknown','error': nếu MATLAB không xác định được một điều kiện, báo lỗi thay vì âm thầm cho qua.
%}

assert(all(passed(:)), ...
    'Nghiem khong thoa day du phuong trinh hoac dieu kien dau.');
%{ 
- passed(:) gom kết quả thành một cột.
- all(...) chỉ đúng nếu tất cả phần tử đều đúng.
- assert(...) cho chương trình tiếp tục khi điều kiện đúng; dừng và báo lỗi khi sai.
%}

% =============================================================================================== 
% G. TAO CAC THOI DIEM KHAO SAT
omega = double(q * B(3) / m);
%{ B(3) là  Bz
- double chuyển kết quả sang số máy.
- Với electron và Bz > 0, omega âm.  
%}

T = 2 * pi / abs(omega);
%{
pi là hằng số ; abs lấy trị tuyệt đối để  T > 0
Khi chỉ có chuyển động quay cyclotron, đây là chu kỳ quay. 
Với điện trường hoặc chuyển động dọc z, toàn bộ quỹ đạo không nhất thiết lặp lại sau T.
%}

N = max(1001, ceil(200 * nPeriods) + 1);
%{
Chọn số điểm lấy mẫu:
Ít nhất 1001 điểm.
Với khoảng khảo sát dài, tăng số điểm để có xấp xỉ ít nhất 200 khoảng lấy mẫu trên mỗi T.

1001 và 200 là lựa chọn để dữ liệu biểu diễn đủ mịn, không phải hằng số vật lý hay bảo đảm sai số của bộ giải. 
%}

tNum = linspace(0, nPeriods * T, N).';
%{ Tạo N thời điểm cách đều từ 0 đến nPeriods*T.  
linspace tạo hàng; ".'" chuyển thành cột N*1 
Tăng N làm việc lấy mẫu và đường vẽ mịn hơn; không làm thay đổi nghiệm symbolic đã được dsolve tìm ở khối D. %}

% =============================================================================================== 
% H. CHUYEN NGHIEM SYMBOLIC THANH DU LIEU SO
%{Mục đích chung của khối H là lấy các công thức toán học dạng ký hiệu (rSym, vSym, aSym, FSym tìm được ở khối D, E) 
thay vào các mốc thời gian cụ thể (tNum tạo ra ở khối G) để thu được một bảng số liệu thực (dataNum) dùng cho việc lưu trữ, in kết quả và vẽ đồ thị.%}

stateSym = [rSym; vSym; aSym; FSym];
% Ghép 12 biểu thức theo thứ tự:
% x y z vx vy vz ax ay az Fx Fy Fz 

dataNum = zeros(N, 12);
%{ Chuẩn bị ma trận:
N hàng: N thời điểm.
12 cột: 12 đại lượng.%} 

for j = 1:12 % Lặp qua từng đại lượng. 
    evalFun = matlabFunction(stateSym(j), 'Vars', t);
%{ Chuyển biểu thức thứ j thành hàm tính số có đầu vào là thời gian.  
Ví dụ, biểu thức symbolic 3t + 2 được chuyển thành một hàm có thể nhận t = 4 và trả về 14.
'Vars',t chỉ rõ biến đầu vào.   
%}

    dataNum(:, j) = arrayfun(evalFun, tNum);
%{Áp dụng evalFun tại từng thời điểm trong tNum, rồi lưu kết quả vào cột j.

Chẳng hạn:
- j=1: tính toàn bộ giá trị x.
- j=2: tính toàn bộ giá trị y.
- j=12: tính toàn bộ giá trị Fz.
Cách tính từng biểu thức scalar này còn xử lý thống nhất các thành phần hằng, như z(t) = 0. %}
end

% =============================================================================================== 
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

% =============================================================================================== 
% J. HIEN THI BAN TOM TAT DE DOC
fprintf('\nKET QUA TINH CHUYEN DONG ELECTRON\n');

fprintf('\nDU LIEU DAU VAO\n');

fprintf('Vi tri dau [m]    : x = %.4g, y = %.4g, z = %.4g\n', ...
    double(r0));
%{
In nhãn và đơn vị.
Ba vị trí %.4g nhận ba thành phần của r0.
%.4g hiển thị bốn chữ số có nghĩa.
double(r0) cung cấp giá trị số để định dạng.
Ba câu lệnh in v0, E, B hoạt động giống vậy, chỉ thay đại lượng và đơn vị.
%}

fprintf('Van toc dau [m/s] : vx = %.4g, vy = %.4g, vz = %.4g\n', ...
    double(v0));

fprintf('Dien truong [V/m] : Ex = %.4g, Ey = %.4g, Ez = %.4g\n', ...
    double(E));

fprintf('Tu truong [T]    : Bx = %.4g, By = %.4g, Bz = %.4g\n', ...
    double(B));

fprintf('\nKHOANG KHAO SAT\n');
fprintf('Tu 0 den %.4f ps\n', out.t(end) * 1e12);
%{
- out.t(end): thời điểm cuối, đơn vị s.
- Nhân 10^12: đổi sang ps.
- %.4f: in bốn chữ số sau dấu thập phân.
%}

fprintf('\nKET QUA TAI THOI DIEM CUOI\n'); 
% Thông báo rõ các giá trị sắp in là tại thời điểm cuối, không phải toàn bộ chuyển động.

fprintf('Vi tri [micromet]: x = %.4f, y = %.4f, z = %.4f\n', ...
    out.R(end, :) * 1e6);
% Lấy vị trí cuối và đổi từ m sang µm. %} 

fprintf('Van toc [km/s]   : vx = %.4f, vy = %.4f, vz = %.4f\n', ...
    out.V(end, :) / 1e3);
% Lấy vận tốc cuối và đổi từ m/s sang km/s bằng cách chia 1000.

fprintf('\nKIEM TRA NGHIEM\n');
fprintf('Dat cac kiem tra phuong trinh va dieu kien dau.\n');
% In thông báo kiểm tra đạt. 

end
