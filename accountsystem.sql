create database accountsystem_moneys;
use accountsystem_moneys;


CREATE TABLE roles (
role_id INT AUTO_INCREMENT PRIMARY KEY,
role_name VARCHAR(50) NOT NULL UNIQUE,
description TEXT
);

select * from roles;


CREATE TABLE departments (
dept_id INT AUTO_INCREMENT PRIMARY KEY,
dept_name VARCHAR(100) NOT NULL,
dept_code VARCHAR(10) UNIQUE,
location VARCHAR(100)
);

CREATE TABLE users (
user_id INT AUTO_INCREMENT PRIMARY KEY,
username VARCHAR(50) NOT NULL UNIQUE,
email VARCHAR(100) NOT NULL UNIQUE,
password_hash VARCHAR(255) NOT NULL,
role_id INT,
dept_id INT,
is_active TINYINT(1) DEFAULT 1,
FOREIGN KEY (role_id) REFERENCES users(role_id),
FOREIGN KEY (dept_id) REFERENCES users(dept_id)
);

CREATE TABLE account_categories (
category_id INT AUTO_INCREMENT PRIMARY KEY,
category_name VARCHAR(100) NOT NULL,
category_type ENUM('Asset','Liability','Equity','Revenue','Expense') NOT NULL,
description TEXT,
created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE chart_of_accounts (
account_id INT AUTO_INCREMENT PRIMARY KEY,
account_code VARCHAR(20) NOT NULL UNIQUE,
account_name VARCHAR(100) NOT NULL,
category_id INT,
parent_account INT DEFAULT NULL,
is_active TINYINT(1) DEFAULT 1,
FOREIGN KEY (category_id) REFERENCES account_categories(category_id),
FOREIGN KEY (parent_account) REFERENCES chart_of_accounts(account_id)
);

CREATE TABLE customers (
customer_id INT AUTO_INCREMENT PRIMARY KEY,
customer_name VARCHAR(150) NOT NULL,
email VARCHAR(100),
phone VARCHAR(20),
address TEXT,
credit_limit DECIMAL(15,2) DEFAULT 0.00,
is_active TINYINT(1) DEFAULT 1
);
select * from customers;
CREATE TABLE vendors (
vendor_id INT AUTO_INCREMENT PRIMARY KEY,
vendor_name VARCHAR(150) NOT NULL,
email VARCHAR(100),
phone VARCHAR(20),
address TEXT,
tax_id VARCHAR(50),
is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE fiscal_years (
fy_id INT AUTO_INCREMENT PRIMARY KEY,
fy_name VARCHAR(20) NOT NULL,
start_date DATE NOT NULL,
end_date DATE NOT NULL,
is_closed TINYINT(1) DEFAULT 0
);

CREATE TABLE journal_entries (
entry_id INT AUTO_INCREMENT PRIMARY KEY,
entry_date DATE NOT NULL,
description TEXT,
reference_no VARCHAR(50),
fy_id INT,
created_by INT,
FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id),
FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE journal_entry_lines (
line_id INT AUTO_INCREMENT PRIMARY KEY,
entry_id INT NOT NULL,
account_id INT NOT NULL,
debit DECIMAL(15,2) DEFAULT 0.00,
credit DECIMAL(15,2) DEFAULT 0.00,
narration VARCHAR(255),
FOREIGN KEY (entry_id) REFERENCES journal_entries(entry_id),
FOREIGN KEY (account_id) REFERENCES chart_of_accounts(account_id)
);

CREATE TABLE invoices (
invoice_id INT AUTO_INCREMENT PRIMARY KEY,
invoice_no VARCHAR(30) NOT NULL UNIQUE,
customer_id INT NOT NULL,
invoice_date DATE NOT NULL,
due_date DATE NOT NULL,
total_amount DECIMAL(15,2) DEFAULT 0.00,
tax_amount DECIMAL(15,2) DEFAULT 0.00,
net_amount DECIMAL(15,2) DEFAULT 0.00,
status ENUM('Draft','Issued','Paid','Cancelled') DEFAULT 'Draft',
created_by INT,
FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE payments (
payment_id INT AUTO_INCREMENT PRIMARY KEY,
invoice_id INT,
payment_date DATE NOT NULL,
amount DECIMAL(15,2) NOT NULL,
payment_method ENUM('Cash','Bank Transfer','Cheque','Online','Card') DEFAULT 'Bank Transfer',
reference_no VARCHAR(50),
received_by INT,
FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id),
FOREIGN KEY (received_by) REFERENCES users(user_id)
);

CREATE TABLE purchase_orders (
po_id INT AUTO_INCREMENT PRIMARY KEY,
po_number VARCHAR(30) NOT NULL UNIQUE,
vendor_id INT NOT NULL,
po_date DATE NOT NULL,
expected_date DATE,
total_amount DECIMAL(15,2) DEFAULT 0.00,
status ENUM('Draft','Approved','Received','Cancelled') DEFAULT 'Draft',
approved_by INT,
created_by INT,
FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id),
FOREIGN KEY (approved_by) REFERENCES users(user_id),
FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE expenses (
expense_id INT AUTO_INCREMENT PRIMARY KEY,
expense_date DATE NOT NULL,
account_id INT NOT NULL,
dept_id INT,
amount DECIMAL(15,2) NOT NULL,
description TEXT,
receipt_ref VARCHAR(50),
approved_by INT,
created_by INT,
FOREIGN KEY (account_id) REFERENCES chart_of_accounts(account_id),
FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
FOREIGN KEY (approved_by) REFERENCES users(user_id),
FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE bank_accounts (
bank_account_id INT AUTO_INCREMENT PRIMARY KEY,
account_no VARCHAR(30) NOT NULL UNIQUE,
bank_name VARCHAR(100) NOT NULL,
branch VARCHAR(100),
account_type ENUM('Current','Savings','Overdraft','Fixed Deposit'), 
balance DECIMAL(15,2),
gl_account_id INT,
is_active TINYINT(1),
FOREIGN KEY (gl_account_id) REFERENCES chart_of_accounts(account_id)
);
select * from bank_accounts;

CREATE TABLE bank_transactions (
txn_id INT AUTO_INCREMENT PRIMARY KEY,
bank_account_id INT NOT NULL,
txn_date DATE NOT NULL,
txn_type ENUM('Credit','Debit') NOT NULL,
amount DECIMAL(15,2) NOT NULL,
description VARCHAR(255),
reference_no VARCHAR(50),
balance_after DECIMAL(15,2),
FOREIGN KEY (bank_account_id) REFERENCES bank_accounts(bank_account_id)
);

CREATE TABLE assets (
asset_id INT AUTO_INCREMENT PRIMARY KEY,
asset_code VARCHAR(20) NOT NULL UNIQUE,
asset_name VARCHAR(150) NOT NULL,
account_id INT NOT NULL,
dept_id INT,
purchase_date DATE,
purchase_cost DECIMAL(15,2) DEFAULT 0.00,
salvage_value DECIMAL(15,2) DEFAULT 0.00,
useful_life_years INT DEFAULT 5,
depreciation_rate DECIMAL(5,2) DEFAULT 20.00,
current_value DECIMAL(15,2) DEFAULT 0.00,
status ENUM('Active','Disposed','Under Repair') DEFAULT 'Active',
FOREIGN KEY (account_id) REFERENCES chart_of_accounts(account_id),
FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE tax_codes (
tax_id INT AUTO_INCREMENT PRIMARY KEY,
tax_code VARCHAR(20) NOT NULL UNIQUE,
tax_name VARCHAR(100) NOT NULL,
tax_rate DECIMAL(5,2) NOT NULL,
tax_type ENUM('GST','VAT','TDS','TCS','Income Tax','Custom Duty','Other'),
is_active TINYINT(1)
);
select * from tax_codes;

CREATE TABLE audit_logs (
log_id INT AUTO_INCREMENT PRIMARY KEY,
user_id INT,
action VARCHAR(50) NOT NULL,
table_name VARCHAR(50) NOT NULL,
record_id INT,
old_value TEXT,
new_value TEXT,
ip_address VARCHAR(45),
FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE budgets (
budget_id INT AUTO_INCREMENT PRIMARY KEY,
fy_id INT NOT NULL,
dept_id INT NOT NULL,
account_id INT NOT NULL,
budget_amount DECIMAL(15,2) NOT NULL,
actual_amount DECIMAL(15,2),
variance DECIMAL(15,2) GENERATED ALWAYS AS (budget_amount - actual_amount) STORED,
approved_by INT,
FOREIGN KEY (fy_id) REFERENCES fiscal_years(fy_id),
FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
FOREIGN KEY (account_id) REFERENCES chart_of_accounts(account_id),
FOREIGN KEY (approved_by) REFERENCES users(user_id)
);

INSERT INTO roles (role_name, description) VALUES
('Admin','Full system access'),('Manager','Department-level access'),
('Accountant','Accounting module access'),('Auditor','Read-only audit access'),
('Cashier','Cash transaction access'),('Supervisor','Supervisory access'),
('Clerk','Data entry access'),('Analyst','Reporting access'),
('Executive','Executive dashboard access'),('Guest','Limited view access'),
('HR','Human resources access'),('IT','System maintenance access'),
('Sales','Sales module access'),('Purchase','Purchase module access'),
('Inventory','Inventory management access'),('Finance','Finance module access'),
('Legal','Legal document access'),('Marketing','Marketing module access'),
('Operations','Operations management access'),('Compliance','Compliance access'),
('Security','Security management access'),('Support','Customer support access'),
('Developer','Development access'),('Tester','QA testing access'),
('Trainer','Training module access'),('Consultant','External consultant access'),
('Vendor','Vendor portal access'),('Customer','Customer portal access'),
('Partner','Partner portal access'),('Intern','Limited intern access'),
('Director','Director-level access'),('VP','Vice-president access'),
('CEO','Chief executive access'),('CFO','Chief financial access'),
('CTO','Chief technology access'),('COO','Chief operations access'),
('Payroll','Payroll processing access'),('Budget','Budget management access'),
('Tax','Tax management access'),('Treasury','Treasury access'),
('Risk','Risk management access'),('Procurement','Procurement access'),
('Logistics','Logistics management access'),('Quality','Quality control access'),
('Research','Research access'),('Planning','Strategic planning access'),
('Reporting','Report generation access'),('Billing','Billing module access'),
('Collections','Collections access'),('Reconciliation','Reconciliation access');

INSERT INTO departments (dept_name, dept_code, location) VALUES
('Finance','FIN','Head Office'),('Human Resources','HR','Head Office'),
('Information Technology','IT','Tech Park'),('Sales','SAL','Branch A'),
('Marketing','MKT','Branch B'),('Operations','OPS','Warehouse'),
('Legal','LEG','Head Office'),('Procurement','PRO','Branch C'),
('Audit','AUD','Head Office'),('Customer Service','CS','Branch D'),
('Research & Development','RD','Tech Park'),('Logistics','LOG','Warehouse'),
('Administration','ADM','Head Office'),('Quality Control','QC','Factory'),
('Payroll','PAY','Head Office'),('Treasury','TRS','Head Office'),
('Tax','TAX','Head Office'),('Budget Planning','BUD','Head Office'),
('Risk Management','RSK','Head Office'),('Compliance','CMP','Head Office'),
('Internal Audit','IAD','Head Office'),('External Relations','EXT','Branch A'),
('Corporate Planning','CPL','Head Office'),('Business Development','BD','Branch B'),
('Training','TRN','Head Office'),('Security','SEC','Head Office'),
('Facilities','FAC','Warehouse'),('Digital Transformation','DT','Tech Park'),
('Data Analytics','DA','Tech Park'),('Customer Relations','CR','Branch D'),
('Supply Chain','SC','Warehouse'),('Import/Export','IE','Port Office'),
('Insurance','INS','Head Office'),('Investments','INV','Head Office'),
('Accounts Payable','AP','Head Office'),('Accounts Receivable','AR','Head Office'),
('Fixed Assets','FA','Head Office'),('Cost Accounting','CA','Head Office'),
('Financial Reporting','FR','Head Office'),('Management Accounting','MA','Head Office'),
('Banking Relations','BR','Head Office'),('Foreign Exchange','FX','Head Office'),
('Sustainability','SUS','Head Office'),('Corporate Governance','CG','Head Office'),
('Mergers & Acquisitions','MA2','Head Office'),('Investor Relations','IR','Head Office'),
('Board Secretariat','BS','Head Office'),('Strategy','STR','Head Office'),
('Innovation','INN','Tech Park'),('Vendor Management','VM','Branch C');

INSERT INTO users (username, email, password_hash, role_id, dept_id) VALUES
('admin01','admin01@company.com','hashed_pw_1',1,1),
('manager01','manager01@company.com','hashed_pw_2',2,1),
('accountant01','acc01@company.com','hashed_pw_3',3,1),
('auditor01','aud01@company.com','hashed_pw_4',4,9),
('cashier01','cash01@company.com','hashed_pw_5',5,1),
('supervisor01','sup01@company.com','hashed_pw_6',6,3),
('clerk01','clerk01@company.com','hashed_pw_7',7,13),
('analyst01','analyst01@company.com','hashed_pw_8',8,29),
('exec01','exec01@company.com','hashed_pw_9',9,23),
('hr01','hr01@company.com','hashed_pw_10',11,2),
('it01','it01@company.com','hashed_pw_11',12,3),
('sales01','sales01@company.com','hashed_pw_12',13,4),
('purchase01','pur01@company.com','hashed_pw_13',14,8),
('inventory01','inv01@company.com','hashed_pw_14',15,12),
('finance01','fin01@company.com','hashed_pw_15',16,1),
('legal01','leg01@company.com','hashed_pw_16',17,7),
('marketing01','mkt01@company.com','hashed_pw_17',18,5),
('ops01','ops01@company.com','hashed_pw_18',19,6),
('compliance01','cmp01@company.com','hashed_pw_19',20,20),
('security01','sec01@company.com','hashed_pw_20',21,26),
('support01','sup01b@company.com','hashed_pw_21',22,10),
('payroll01','pay01@company.com','hashed_pw_22',37,15),
('tax01','tax01@company.com','hashed_pw_23',39,17),
('treasury01','tre01@company.com','hashed_pw_24',40,16),
('risk01','risk01@company.com','hashed_pw_25',41,19),
('procurement01','proc01@company.com','hashed_pw_26',42,8),
('logistics01','log01@company.com','hashed_pw_27',43,12),
('quality01','qlt01@company.com','hashed_pw_28',44,14),
('research01','res01@company.com','hashed_pw_29',45,11),
('planning01','plan01@company.com','hashed_pw_30',46,23),
('billing01','bill01@company.com','hashed_pw_31',48,35),
('collections01','col01@company.com','hashed_pw_32',49,36),
('recon01','rec01@company.com','hashed_pw_33',50,38),
('director01','dir01@company.com','hashed_pw_34',31,1),
('vp01','vp01@company.com','hashed_pw_35',32,1),
('ceo01','ceo01@company.com','hashed_pw_36',33,1),
('cfo01','cfo01@company.com','hashed_pw_37',34,1),
('cto01','cto01@company.com','hashed_pw_38',35,3),
('coo01','coo01@company.com','hashed_pw_39',36,6),
('vendor01','ven01@company.com','hashed_pw_40',27,50),
('customer01','cust01@company.com','hashed_pw_41',28,30),
('partner01','part01@company.com','hashed_pw_42',29,22),
('intern01','int01@company.com','hashed_pw_43',30,2),
('consultant01','cons01@company.com','hashed_pw_44',26,23),
('trainer01','train01@company.com','hashed_pw_45',25,25),
('budget01','bud01@company.com','hashed_pw_46',38,18),
('reporter01','rep01@company.com','hashed_pw_47',47,39),
('accountant02','acc02@company.com','hashed_pw_48',3,1),
('manager02','mgr02@company.com','hashed_pw_49',2,5),
('admin02','adm02@company.com','hashed_pw_50',1,13);

INSERT INTO account_categories (category_name, category_type, description) VALUES
('Current Assets','Asset','Short-term assets'),('Fixed Assets','Asset','Long-term assets'),
('Intangible Assets','Asset','Non-physical assets'),('Investments','Asset','Long-term investments'),
('Current Liabilities','Liability','Short-term obligations'),
('Long-term Liabilities','Liability','Long-term obligations'),
('Owner Equity','Equity','Owner contributed capital'),
('Retained Earnings','Equity','Accumulated profits'),
('Sales Revenue','Revenue','Revenue from sales'),
('Service Revenue','Revenue','Revenue from services'),
('Interest Income','Revenue','Income from interest'),
('Other Income','Revenue','Miscellaneous income'),
('Cost of Goods Sold','Expense','Direct production costs'),
('Operating Expenses','Expense','Day-to-day expenses'),
('Administrative Expenses','Expense','Admin costs'),
('Selling Expenses','Expense','Marketing and sales costs'),
('Financial Expenses','Expense','Interest and finance charges'),
('Depreciation','Expense','Asset depreciation'),
('Tax Expense','Expense','Income tax expense'),
('Payroll Expense','Expense','Employee salary costs'),
('Utilities Expense','Expense','Electricity, water, etc.'),
('Rent Expense','Expense','Office and warehouse rent'),
('Insurance Expense','Expense','Insurance premiums'),
('Repairs & Maintenance','Expense','Asset maintenance costs'),
('Travel & Entertainment','Expense','Business travel costs'),
('Research & Development','Expense','R&D costs'),
('Amortization','Expense','Intangible asset amortization'),
('Bad Debt Expense','Expense','Uncollectible receivables'),
('Dividend','Equity','Dividends paid out'),
('Share Capital','Equity','Issued share capital'),
('Debentures','Liability','Long-term debt instruments'),
('Bank Loans','Liability','Borrowed funds from banks'),
('Trade Payables','Liability','Amounts owed to suppliers'),
('Trade Receivables','Asset','Amounts due from customers'),
('Cash & Equivalents','Asset','Cash and liquid assets'),
('Prepaid Expenses','Asset','Advance payments'),
('Accrued Liabilities','Liability','Accrued but unpaid costs'),
('Deferred Revenue','Liability','Revenue received in advance'),
('Inventory','Asset','Stock of goods'),
('Property','Asset','Land and buildings'),
('Plant & Equipment','Asset','Machinery and equipment'),
('Vehicles','Asset','Company vehicles'),
('Furniture','Asset','Office furniture'),
('IT Equipment','Asset','Computers and servers'),
('Goodwill','Asset','Acquired goodwill'),
('Patents','Asset','Intellectual property'),
('Bonds Payable','Liability','Issued bonds'),
('Minority Interest','Equity','Non-controlling interest'),
('Capital Reserves','Equity','Non-distributable reserves'),
('General Reserves','Equity','Distributable reserves');

INSERT INTO chart_of_accounts (account_code, account_name, category_id) VALUES
('1000','Cash',35),('1010','Petty Cash',35),('1020','Bank - Current Account',35),
('1030','Bank - Savings Account',35),('1100','Accounts Receivable',34),
('1110','Notes Receivable',34),('1200','Inventory',39),('1210','Raw Materials',39),
('1300','Prepaid Insurance',36),('1310','Prepaid Rent',36),
('1500','Land',40),('1510','Buildings',40),('1520','Machinery',41),
('1530','Vehicles',42),('1540','Furniture & Fixtures',43),
('1550','IT Equipment',44),('1600','Goodwill',45),('1610','Patents',46),
('2000','Accounts Payable',33),('2010','Notes Payable',33),
('2100','Salaries Payable',37),('2110','Tax Payable',37),
('2200','Accrued Expenses',37),('2300','Deferred Revenue',38),
('2500','Bank Loan - Long Term',32),('2510','Debentures',31),
('3000','Share Capital',30),('3010','Capital Reserves',49),
('3020','General Reserves',50),('3030','Retained Earnings',8),
('4000','Sales Revenue',9),('4010','Service Revenue',10),
('4020','Interest Income',11),('4030','Other Income',12),
('5000','Cost of Goods Sold',13),('5100','Salaries Expense',20),
('5200','Rent Expense',22),('5300','Utilities Expense',21),
('5400','Depreciation Expense',18),('5500','Insurance Expense',23),
('5600','Advertising Expense',16),('5700','Travel Expense',25),
('5800','Repairs & Maintenance',24),('5900','Bank Charges',17),
('6000','Income Tax Expense',19),('6100','Interest Expense',17),
('6200','Bad Debt Expense',28),('6300','Amortization',27),
('6400','R&D Expense',26),('6500','Miscellaneous Expense',14);

INSERT INTO customers (customer_name, email, phone, address, credit_limit) VALUES
('Alpha Corp','alpha@corp.com','9000000001','123 Main St, City A',100000.00),
('Beta Ltd','beta@ltd.com','9000000002','456 Oak Ave, City B',200000.00),
('Gamma Inc','gamma@inc.com','9000000003','789 Pine Rd, City C',150000.00),
('Delta Enterprises','delta@ent.com','9000000004','321 Elm St, City D',250000.00),
('Epsilon Solutions','epsilon@sol.com','9000000005','654 Maple Dr, City E',180000.00),
('Zeta Trading','zeta@trade.com','9000000006','987 Cedar Ln, City F',90000.00),
('Eta Exports','eta@exp.com','9000000007','147 Birch Blvd, City G',120000.00),
('Theta Imports','theta@imp.com','9000000008','258 Spruce Ave, City H',300000.00),
('Iota Services','iota@svc.com','9000000009','369 Willow Way, City I',75000.00),
('Kappa Retail','kappa@ret.com','9000000010','741 Ash St, City J',220000.00),
('Lambda Logistics','lambda@log.com','9000000011','852 Oak Blvd, City K',140000.00),
('Mu Manufacturing','mu@mfg.com','9000000012','963 Pine Ave, City L',500000.00),
('Nu Networks','nu@net.com','9000000013','159 Elm Rd, City M',80000.00),
('Xi Exports','xi@exp.com','9000000014','267 Maple St, City N',110000.00),
('Omicron Oil','omicron@oil.com','9000000015','375 Cedar Ave, City O',600000.00),
('Pi Pharma','pi@pharma.com','9000000016','483 Birch Dr, City P',350000.00),
('Rho Retail','rho@ret.com','9000000017','591 Spruce Ln, City Q',160000.00),
('Sigma Steel','sigma@steel.com','9000000018','629 Willow Blvd, City R',450000.00),
('Tau Textiles','tau@tex.com','9000000019','737 Ash Ave, City S',200000.00),
('Upsilon Utilities','upsilon@util.com','9000000020','845 Oak Dr, City T',175000.00),
('Phi Foods','phi@foods.com','9000000021','953 Pine St, City U',130000.00),
('Chi Chemicals','chi@chem.com','9000000022','161 Elm Ave, City V',280000.00),
('Psi Plastics','psi@plas.com','9000000023','279 Maple Rd, City W',95000.00),
('Omega Organics','omega@org.com','9000000024','387 Cedar Blvd, City X',210000.00),
('Alpha2 Auto','alpha2@auto.com','9000000025','495 Birch St, City Y',320000.00),
('Beta2 Books','beta2@books.com','9000000026','513 Spruce Ave, City Z',55000.00),
('Gamma2 Gaming','gamma2@game.com','9000000027','621 Willow Dr, City AA',70000.00),
('Delta2 Design','delta2@des.com','9000000028','729 Ash Ln, City BB',88000.00),
('Epsilon2 Electronics','eps2@elec.com','9000000029','837 Oak Rd, City CC',400000.00),
('Zeta2 Zinc','zeta2@zinc.com','9000000030','945 Pine Blvd, City DD',190000.00),
('Eta2 Energy','eta2@energy.com','9000000031','153 Elm Dr, City EE',700000.00),
('Theta2 Tech','theta2@tech.com','9000000032','261 Maple Ave, City FF',550000.00),
('Iota2 Insurance','iota2@ins.com','9000000033','369 Cedar St, City GG',240000.00),
('Kappa2 Kraft','kappa2@kft.com','9000000034','477 Birch Rd, City HH',115000.00),
('Lambda2 Leather','lambda2@lea.com','9000000035','585 Spruce Blvd, City II',105000.00),
('Mu2 Media','mu2@media.com','9000000036','693 Willow Ave, City JJ',85000.00),
('Nu2 Nutrition','nu2@nut.com','9000000037','791 Ash Dr, City KK',145000.00),
('Xi2 Xenon','xi2@xen.com','9000000038','809 Oak Ln, City LL',230000.00),
('Omicron2 Optics','omi2@opt.com','9000000039','917 Pine Rd, City MM',195000.00),
('Pi2 Packaging','pi2@pkg.com','9000000040','125 Elm Ave, City NN',165000.00),
('Rho2 Robotics','rho2@rob.com','9000000041','233 Maple Blvd, City OO',510000.00),
('Sigma2 Software','sigma2@sw.com','9000000042','341 Cedar Dr, City PP',420000.00),
('Tau2 Timber','tau2@tim.com','9000000043','449 Birch Ave, City QQ',275000.00),
('Upsilon2 Urban','ups2@urb.com','9000000044','557 Spruce Rd, City RR',135000.00),
('Phi2 Finance','phi2@fin.com','9000000045','665 Willow St, City SS',380000.00),
('Chi2 Construction','chi2@con.com','9000000046','773 Ash Blvd, City TT',490000.00),
('Psi2 Petroleum','psi2@pet.com','9000000047','881 Oak Ave, City UU',750000.00),
('Omega2 Office','omega2@off.com','9000000048','989 Pine Dr, City VV',125000.00),
('Alpha3 Aerospace','alp3@aero.com','9000000049','197 Elm Ln, City WW',800000.00),
('Beta3 Biotech','beta3@bio.com','9000000050','305 Maple Rd, City XX',650000.00);

INSERT INTO vendors (vendor_name, email, phone, address, tax_id) VALUES
('Apex Supplies','apex@sup.com','8000000001','10 Supply Rd, City A','TAX001'),
('Base Materials','base@mat.com','8000000002','20 Material Ave, City B','TAX002'),
('Core Components','core@comp.com','8000000003','30 Component St, City C','TAX003'),
('Dura Products','dura@prod.com','8000000004','40 Product Blvd, City D','TAX004'),
('Elite Equipment','elite@equip.com','8000000005','50 Equipment Ln, City E','TAX005'),
('First Fabricators','first@fab.com','8000000006','60 Fabrication Dr, City F','TAX006'),
('Global Goods','global@gds.com','8000000007','70 Goods Way, City G','TAX007'),
('Horizon Hardware','hor@hard.com','8000000008','80 Hardware Rd, City H','TAX008'),
('Ideal Industries','ideal@ind.com','8000000009','90 Industry Ave, City I','TAX009'),
('Junction Junction','junc@jnc.com','8000000010','100 Junction St, City J','TAX010'),
('Kilo Kraft','kilo@kft.com','8000000011','110 Kraft Blvd, City K','TAX011'),
('Lima Lumber','lima@lmb.com','8000000012','120 Lumber Ln, City L','TAX012'),
('Metro Metals','metro@met.com','8000000013','130 Metal Dr, City M','TAX013'),
('Nova Networks','nova@net.com','8000000014','140 Network Way, City N','TAX014'),
('Orbit Office','orbit@off.com','8000000015','150 Office Rd, City O','TAX015'),
('Prime Parts','prime@pts.com','8000000016','160 Parts Ave, City P','TAX016'),
('Quest Quality','quest@qlt.com','8000000017','170 Quality St, City Q','TAX017'),
('Rapid Resources','rapid@res.com','8000000018','180 Resource Blvd, City R','TAX018'),
('Star Steel','star@stl.com','8000000019','190 Steel Ln, City S','TAX019'),
('Top Textiles','top@tex.com','8000000020','200 Textile Dr, City T','TAX020'),
('Ultra Utilities','ultra@util.com','8000000021','210 Utility Way, City U','TAX021'),
('Vertex Ventures','vert@ven.com','8000000022','220 Venture Rd, City V','TAX022'),
('Wide Wood','wide@wd.com','8000000023','230 Wood Ave, City W','TAX023'),
('Xtra Xpress','xtra@xpr.com','8000000024','240 Xpress St, City X','TAX024'),
('Yellow Yard','yell@yrd.com','8000000025','250 Yard Blvd, City Y','TAX025'),
('Zenith Zone','zen@zone.com','8000000026','260 Zone Ln, City Z','TAX026'),
('Acro Adhesives','acro@adh.com','8000000027','270 Adhesive Dr, City AA','TAX027'),
('Bright Bearings','bri@bear.com','8000000028','280 Bearing Way, City BB','TAX028'),
('Clear Cables','clear@cab.com','8000000029','290 Cable Rd, City CC','TAX029'),
('Deep Dyes','deep@dye.com','8000000030','300 Dye Ave, City DD','TAX030'),
('Euro Electronics','euro@ele.com','8000000031','310 Electronic St, City EE','TAX031'),
('Fast Fasteners','fast@fas.com','8000000032','320 Fastener Blvd, City FF','TAX032'),
('Grand Gaskets','grand@gas.com','8000000033','330 Gasket Ln, City GG','TAX033'),
('High Hydraulics','high@hyd.com','8000000034','340 Hydraulic Dr, City HH','TAX034'),
('Inter Insulators','inter@ins.com','8000000035','350 Insulator Way, City II','TAX035'),
('Just Joints','just@jnt.com','8000000036','360 Joint Rd, City JJ','TAX036'),
('Key Kits','key@kts.com','8000000037','370 Kit Ave, City KK','TAX037'),
('Link Labels','link@lbl.com','8000000038','380 Label St, City LL','TAX038'),
('Mega Moulds','mega@mld.com','8000000039','390 Mould Blvd, City MM','TAX039'),
('Next Nuts','next@nut.com','8000000040','400 Nut Ln, City NN','TAX040'),
('Open Oils','open@oil.com','8000000041','410 Oil Dr, City OO','TAX041'),
('Pure Paints','pure@pnt.com','8000000042','420 Paint Way, City PP','TAX042'),
('Quick Quartz','quick@qtz.com','8000000043','430 Quartz Rd, City QQ','TAX043'),
('Real Rubber','real@rub.com','8000000044','440 Rubber Ave, City RR','TAX044'),
('Safe Screws','safe@scr.com','8000000045','450 Screw St, City SS','TAX045'),
('True Tools','true@tls.com','8000000046','460 Tool Blvd, City TT','TAX046'),
('Uni Uniforms','uni@uni.com','8000000047','470 Uniform Ln, City UU','TAX047'),
('Vast Valves','vast@val.com','8000000048','480 Valve Dr, City VV','TAX048'),
('Wave Wiring','wave@wir.com','8000000049','490 Wiring Way, City WW','TAX049'),
('Xtreme Xpanders','xtrm@xpd.com','8000000050','500 Expander Rd, City XX','TAX050');

INSERT INTO fiscal_years (fy_name, start_date, end_date, is_closed) VALUES
('FY2000','2000-04-01','2001-03-31',1),('FY2001','2001-04-01','2002-03-31',1),
('FY2002','2002-04-01','2003-03-31',1),('FY2003','2003-04-01','2004-03-31',1),
('FY2004','2004-04-01','2005-03-31',1),('FY2005','2005-04-01','2006-03-31',1),
('FY2006','2006-04-01','2007-03-31',1),('FY2007','2007-04-01','2008-03-31',1),
('FY2008','2008-04-01','2009-03-31',1),('FY2009','2009-04-01','2010-03-31',1),
('FY2010','2010-04-01','2011-03-31',1),('FY2011','2011-04-01','2012-03-31',1),
('FY2012','2012-04-01','2013-03-31',1),('FY2013','2013-04-01','2014-03-31',1),
('FY2014','2014-04-01','2015-03-31',1),('FY2015','2015-04-01','2016-03-31',1),
('FY2016','2016-04-01','2017-03-31',1),('FY2017','2017-04-01','2018-03-31',1),
('FY2018','2018-04-01','2019-03-31',1),('FY2019','2019-04-01','2020-03-31',1),
('FY2020','2020-04-01','2021-03-31',1),('FY2021','2021-04-01','2022-03-31',1),
('FY2022','2022-04-01','2023-03-31',1),('FY2023','2023-04-01','2024-03-31',1),
('FY2024','2024-04-01','2025-03-31',0),('FY2025','2025-04-01','2026-03-31',0),
('FY2026','2026-04-01','2027-03-31',0),('FY1999','1999-04-01','2000-03-31',1),
('FY1998','1998-04-01','1999-03-31',1),('FY1997','1997-04-01','1998-03-31',1),
('FY1996','1996-04-01','1997-03-31',1),('FY1995','1995-04-01','1996-03-31',1),
('FY1994','1994-04-01','1995-03-31',1),('FY1993','1993-04-01','1994-03-31',1),
('FY1992','1992-04-01','1993-03-31',1),('FY1991','1991-04-01','1992-03-31',1),
('FY1990','1990-04-01','1991-03-31',1),('FY1989','1989-04-01','1990-03-31',1),
('FY1988','1988-04-01','1989-03-31',1),('FY1987','1987-04-01','1988-03-31',1),
('FY1986','1986-04-01','1987-03-31',1),('FY1985','1985-04-01','1986-03-31',1),
('FY1984','1984-04-01','1985-03-31',1),('FY1983','1983-04-01','1984-03-31',1),
('FY1982','1982-04-01','1983-03-31',1),('FY1981','1981-04-01','1982-03-31',1),
('FY1980','1980-04-01','1981-03-31',1),('FY1979','1979-04-01','1980-03-31',1),
('FY1978','1978-04-01','1979-03-31',1),('FY1977','1977-04-01','1978-03-31',1);

INSERT INTO journal_entries (entry_date, description, reference_no, fy_id, created_by) VALUES
('2024-04-01','Opening entry FY2024','JE-0001',25,3),
('2024-04-05','Cash sales','JE-0002',25,5),
('2024-04-10','Vendor payment - Apex Supplies','JE-0003',25,3),
('2024-04-15','Salary payment April','JE-0004',25,22),
('2024-04-20','Rent payment April','JE-0005',25,3),
('2024-04-25','Customer receipt - Alpha Corp','JE-0006',25,5),
('2024-05-01','Utility payment May','JE-0007',25,3),
('2024-05-05','Inventory purchase','JE-0008',25,14),
('2024-05-10','Bank loan interest','JE-0009',25,15),
('2024-05-15','Depreciation May','JE-0010',25,3),
('2024-05-20','Sales invoice - Beta Ltd','JE-0011',25,12),
('2024-05-25','Purchase return','JE-0012',25,26),
('2024-06-01','Salary payment June','JE-0013',25,22),
('2024-06-05','Insurance premium','JE-0014',25,3),
('2024-06-10','Petty cash reimbursement','JE-0015',25,7),
('2024-06-15','Customer advance - Gamma Inc','JE-0016',25,5),
('2024-06-20','Fixed asset purchase','JE-0017',25,3),
('2024-06-25','Tax payment Q1','JE-0018',25,23),
('2024-07-01','Opening balance adjustment','JE-0019',25,1),
('2024-07-05','Bank transfer','JE-0020',25,24),
('2024-07-10','Sales return','JE-0021',25,12),
('2024-07-15','Salary payment July','JE-0022',25,22),
('2024-07-20','Vendor advance','JE-0023',25,26),
('2024-07-25','Utilities July','JE-0024',25,3),
('2024-08-01','Rent August','JE-0025',25,3),
('2024-08-05','Customer payment - Delta Enterprises','JE-0026',25,5),
('2024-08-10','Inventory adjustment','JE-0027',25,14),
('2024-08-15','Depreciation August','JE-0028',25,3),
('2024-08-20','Bad debt write-off','JE-0029',25,47),
('2024-08-25','Bank charges August','JE-0030',25,3),
('2024-09-01','Salary September','JE-0031',25,22),
('2024-09-05','Purchase - Core Components','JE-0032',25,26),
('2024-09-10','Sales - Epsilon Solutions','JE-0033',25,12),
('2024-09-15','Loan repayment','JE-0034',25,24),
('2024-09-20','Insurance claim receipt','JE-0035',25,3),
('2024-09-25','Dividend payment','JE-0036',25,37),
('2024-10-01','Rent October','JE-0037',25,3),
('2024-10-05','Petty cash October','JE-0038',25,7),
('2024-10-10','Customer receipt - Zeta Trading','JE-0039',25,5),
('2024-10-15','Salary October','JE-0040',25,22),
('2024-10-20','Depreciation October','JE-0041',25,3),
('2024-10-25','Vendor payment - Metro Metals','JE-0042',25,26),
('2024-11-01','Tax provision Q2','JE-0043',25,23),
('2024-11-05','Sales - Theta Imports','JE-0044',25,12),
('2024-11-10','Salary November','JE-0045',25,22),
('2024-11-15','Utilities November','JE-0046',25,3),
('2024-11-20','Rent November','JE-0047',25,3),
('2024-11-25','Year-end accruals','JE-0048',25,3),
('2024-12-01','Closing entry preparation','JE-0049',25,1),
('2024-12-31','Closing entry FY2024','JE-0050',25,1);

INSERT INTO journal_entry_lines (entry_id, account_id, debit, credit, narration) VALUES
(1,1,500000.00,0,'Cash opening balance'),(1,27,0,500000.00,'Share capital opening'),
(2,1,150000.00,0,'Cash sales receipt'),(2,31,0,150000.00,'Sales revenue'),
(3,19,50000.00,0,'AP payment to Apex'),(3,1,0,50000.00,'Cash paid'),
(4,36,80000.00,0,'Salary expense April'),(4,21,0,80000.00,'Salaries payable'),
(5,37,15000.00,0,'Rent expense April'),(5,1,0,15000.00,'Cash paid for rent'),
(6,1,30000.00,0,'Receipt from Alpha Corp'),(6,5,0,30000.00,'AR cleared'),
(7,38,5000.00,0,'Utility expense May'),(7,1,0,5000.00,'Cash paid'),
(8,7,200000.00,0,'Inventory purchased'),(8,19,0,200000.00,'AP to vendor'),
(9,46,10000.00,0,'Interest expense May'),(9,1,0,10000.00,'Interest paid'),
(10,39,8000.00,0,'Depreciation May'),(10,15,0,8000.00,'Acc dep adjusted'),
(11,5,75000.00,0,'AR from Beta Ltd'),(11,31,0,75000.00,'Sales revenue'),
(12,19,20000.00,0,'Purchase return credit'),(12,7,0,20000.00,'Inventory reduced'),
(13,36,85000.00,0,'Salary June'),(13,21,0,85000.00,'Salary payable'),
(14,40,12000.00,0,'Insurance premium June'),(14,1,0,12000.00,'Cash paid'),
(15,2,2000.00,0,'Petty cash reimb'),(15,1,0,2000.00,'Cash reduced'),
(16,1,50000.00,0,'Advance from Gamma'),(16,24,0,50000.00,'Deferred revenue'),
(17,13,300000.00,0,'Asset purchase'),(17,1,0,300000.00,'Cash paid'),
(18,45,40000.00,0,'Tax payment Q1'),(18,1,0,40000.00,'Cash paid'),
(19,1,10000.00,0,'Balance adjustment'),(19,30,0,10000.00,'Retained earnings'),
(20,3,100000.00,0,'Transfer to savings'),(20,1,0,100000.00,'Current to savings'),
(21,31,25000.00,0,'Sales return debit'),(21,5,0,25000.00,'AR credit'),
(22,36,88000.00,0,'Salary July'),(22,21,0,88000.00,'Salary payable'),
(23,19,60000.00,0,'Advance to vendor'),(23,1,0,60000.00,'Cash paid'),
(24,38,6000.00,0,'Utilities July'),(24,1,0,6000.00,'Cash paid'),
(25,37,15000.00,0,'Rent August'),(25,1,0,15000.00,'Cash paid'),
(26,1,90000.00,0,'Receipt from Delta'),(26,5,0,90000.00,'AR cleared'),
(27,7,5000.00,0,'Inventory adj up'),(27,35,0,5000.00,'COGS reduced'),
(28,39,8000.00,0,'Depreciation August'),(28,15,0,8000.00,'Acc dep'),
(29,47,12000.00,0,'Bad debt write-off'),(29,5,0,12000.00,'AR reduced'),
(30,44,1500.00,0,'Bank charges Aug'),(30,1,0,1500.00,'Cash paid'),
(31,36,88000.00,0,'Salary September'),(31,21,0,88000.00,'Salary payable'),
(32,7,120000.00,0,'Purchase from Core'),(32,19,0,120000.00,'AP increased'),
(33,5,95000.00,0,'AR from Epsilon'),(33,31,0,95000.00,'Sales revenue'),
(34,25,200000.00,0,'Loan principal repaid'),(34,1,0,200000.00,'Cash paid'),
(35,1,30000.00,0,'Insurance claim'),(35,12,0,30000.00,'Other income'),
(36,29,50000.00,0,'Dividend paid'),(36,1,0,50000.00,'Cash paid'),
(37,37,15000.00,0,'Rent October'),(37,1,0,15000.00,'Cash paid'),
(38,2,3000.00,0,'Petty cash Oct'),(38,1,0,3000.00,'Cash reduced'),
(39,1,45000.00,0,'Receipt from Zeta'),(39,5,0,45000.00,'AR cleared'),
(40,36,88000.00,0,'Salary October'),(40,21,0,88000.00,'Salary payable'),
(41,39,8000.00,0,'Depreciation October'),(41,15,0,8000.00,'Acc dep'),
(42,19,75000.00,0,'Payment to Metro'),(42,1,0,75000.00,'Cash paid'),
(43,45,45000.00,0,'Tax provision Q2'),(43,22,0,45000.00,'Accrued tax'),
(44,5,110000.00,0,'AR from Theta'),(44,31,0,110000.00,'Sales revenue'),
(45,36,88000.00,0,'Salary November'),(45,21,0,88000.00,'Salary payable'),
(46,38,6000.00,0,'Utilities November'),(46,1,0,6000.00,'Cash paid'),
(47,37,15000.00,0,'Rent November'),(47,1,0,15000.00,'Cash paid'),
(48,22,30000.00,0,'Year-end accruals'),(48,14,0,30000.00,'Expenses accrued'),
(49,30,500000.00,0,'Closing net income'),(49,31,0,500000.00,'Revenue closed'),
(50,31,500000.00,0,'Close revenue to RE'),(50,30,0,500000.00,'Retained earnings');

INSERT INTO invoices (invoice_no, customer_id, invoice_date, due_date, total_amount, tax_amount, net_amount, status,
created_by) VALUES
('INV-001',1,'2024-04-05','2024-05-05',118000.00,18000.00,100000.00,'Paid',12),
('INV-002',2,'2024-04-10','2024-05-10',59000.00,9000.00,50000.00,'Paid',12),
('INV-003',3,'2024-04-15','2024-05-15',177000.00,27000.00,150000.00,'Issued',12),
('INV-004',4,'2024-04-20','2024-05-20',236000.00,36000.00,200000.00,'Paid',12),
('INV-005',5,'2024-04-25','2024-05-25',88500.00,13500.00,75000.00,'Issued',12),
('INV-006',6,'2024-05-01','2024-05-31',47200.00,7200.00,40000.00,'Paid',12),
('INV-007',7,'2024-05-05','2024-06-04',118000.00,18000.00,100000.00,'Paid',12),
('INV-008',8,'2024-05-10','2024-06-09',295000.00,45000.00,250000.00,'Issued',12),
('INV-009',9,'2024-05-15','2024-06-14',35400.00,5400.00,30000.00,'Draft',12),
('INV-010',10,'2024-05-20','2024-06-19',212400.00,32400.00,180000.00,'Paid',12),
('INV-011',11,'2024-05-25','2024-06-24',141600.00,21600.00,120000.00,'Issued',12),
('INV-012',12,'2024-06-01','2024-07-01',472000.00,72000.00,400000.00,'Paid',12),
('INV-013',13,'2024-06-05','2024-07-05',94400.00,14400.00,80000.00,'Paid',12),
('INV-014',14,'2024-06-10','2024-07-10',118000.00,18000.00,100000.00,'Issued',12),
('INV-015',15,'2024-06-15','2024-07-15',590000.00,90000.00,500000.00,'Paid',12),
('INV-016',16,'2024-06-20','2024-07-20',354000.00,54000.00,300000.00,'Paid',12),
('INV-017',17,'2024-06-25','2024-07-25',177000.00,27000.00,150000.00,'Issued',12),
('INV-018',18,'2024-07-01','2024-07-31',472000.00,72000.00,400000.00,'Paid',12),
('INV-019',19,'2024-07-05','2024-08-04',212400.00,32400.00,180000.00,'Draft',12),
('INV-020',20,'2024-07-10','2024-08-09',177000.00,27000.00,150000.00,'Paid',12),
('INV-021',21,'2024-07-15','2024-08-14',141600.00,21600.00,120000.00,'Paid',12),
('INV-022',22,'2024-07-20','2024-08-19',295000.00,45000.00,250000.00,'Issued',12),
('INV-023',23,'2024-07-25','2024-08-24',106200.00,16200.00,90000.00,'Paid',12),
('INV-024',24,'2024-08-01','2024-08-31',212400.00,32400.00,180000.00,'Paid',12),
('INV-025',25,'2024-08-05','2024-09-04',354000.00,54000.00,300000.00,'Issued',12),
('INV-026',26,'2024-08-10','2024-09-09',59000.00,9000.00,50000.00,'Paid',12),
('INV-027',27,'2024-08-15','2024-09-14',82600.00,12600.00,70000.00,'Paid',12),
('INV-028',28,'2024-08-20','2024-09-19',106200.00,16200.00,90000.00,'Draft',12),
('INV-029',29,'2024-08-25','2024-09-24',413000.00,63000.00,350000.00,'Paid',12),
('INV-030',30,'2024-09-01','2024-10-01',206500.00,31500.00,175000.00,'Paid',12),
('INV-031',31,'2024-09-05','2024-10-05',708000.00,108000.00,600000.00,'Issued',12),
('INV-032',32,'2024-09-10','2024-10-10',590000.00,90000.00,500000.00,'Paid',12),
('INV-033',33,'2024-09-15','2024-10-15',236000.00,36000.00,200000.00,'Paid',12),
('INV-034',34,'2024-09-20','2024-10-20',118000.00,18000.00,100000.00,'Issued',12),
('INV-035',35,'2024-09-25','2024-10-25',106200.00,16200.00,90000.00,'Paid',12),
('INV-036',36,'2024-10-01','2024-10-31',94400.00,14400.00,80000.00,'Paid',12),
('INV-037',37,'2024-10-05','2024-11-04',154090.00,23490.00,130600.00,'Issued',12),
('INV-038',38,'2024-10-10','2024-11-09',248760.00,37960.00,210800.00,'Paid',12),
('INV-039',39,'2024-10-15','2024-11-14',200300.00,30570.00,169730.00,'Paid',12),
('INV-040',40,'2024-10-20','2024-11-19',162840.00,24840.00,138000.00,'Draft',12),
('INV-041',41,'2024-10-25','2024-11-24',531000.00,81000.00,450000.00,'Paid',12),
('INV-042',42,'2024-10-30','2024-11-29',413000.00,63000.00,350000.00,'Paid',12),
('INV-043',43,'2024-11-05','2024-12-05',283600.00,43300.00,240300.00,'Issued',12),
('INV-044',44,'2024-11-10','2024-12-10',148680.00,22680.00,126000.00,'Paid',12),
('INV-045',45,'2024-11-15','2024-12-15',389400.00,59400.00,330000.00,'Paid',12),
('INV-046',46,'2024-11-20','2024-12-20',496450.00,75750.00,420700.00,'Issued',12),
('INV-047',47,'2024-11-25','2024-12-25',767500.00,117000.00,650500.00,'Paid',12),
('INV-048',48,'2024-12-01','2025-01-01',135800.00,20700.00,115100.00,'Paid',12),
('INV-049',49,'2024-12-10','2025-01-10',826000.00,126000.00,700000.00,'Draft',12),
('INV-050',50,'2024-12-15','2025-01-15',649000.00,99000.00,550000.00,'Issued',12);

INSERT INTO payments (invoice_id, payment_date, amount, payment_method, reference_no, received_by) VALUES
(1,'2024-04-30',118000.00,'Bank Transfer','PAY-001',5),
(2,'2024-05-08',59000.00,'Cheque','PAY-002',5),
(4,'2024-05-18',236000.00,'Bank Transfer','PAY-003',5),
(6,'2024-05-29',47200.00,'Cash','PAY-004',5),
(7,'2024-05-30',118000.00,'Online','PAY-005',5),
(10,'2024-06-15',212400.00,'Bank Transfer','PAY-006',5),
(12,'2024-06-28',472000.00,'Bank Transfer','PAY-007',5),
(13,'2024-07-02',94400.00,'Cheque','PAY-008',5),
(15,'2024-07-10',590000.00,'Bank Transfer','PAY-009',5),
(16,'2024-07-18',354000.00,'Bank Transfer','PAY-010',5),
(18,'2024-07-28',472000.00,'Online','PAY-011',5),
(20,'2024-08-05',177000.00,'Cheque','PAY-012',5),
(21,'2024-08-10',141600.00,'Cash','PAY-013',5),
(23,'2024-08-20',106200.00,'Bank Transfer','PAY-014',5),
(24,'2024-08-28',212400.00,'Online','PAY-015',5),
(26,'2024-09-05',59000.00,'Cheque','PAY-016',5),
(27,'2024-09-10',82600.00,'Cash','PAY-017',5),
(29,'2024-09-20',413000.00,'Bank Transfer','PAY-018',5),
(30,'2024-09-28',206500.00,'Bank Transfer','PAY-019',5),
(32,'2024-10-05',590000.00,'Bank Transfer','PAY-020',5),
(33,'2024-10-12',236000.00,'Online','PAY-021',5),
(35,'2024-10-22',106200.00,'Cheque','PAY-022',5),
(36,'2024-10-28',94400.00,'Cash','PAY-023',5),
(38,'2024-11-05',248760.00,'Bank Transfer','PAY-024',5),
(39,'2024-11-12',200300.00,'Online','PAY-025',5),
(41,'2024-11-22',531000.00,'Bank Transfer','PAY-026',5),
(42,'2024-11-28',413000.00,'Bank Transfer','PAY-027',5),
(44,'2024-12-05',148680.00,'Cheque','PAY-028',5),
(45,'2024-12-12',389400.00,'Bank Transfer','PAY-029',5),
(47,'2024-12-22',767500.00,'Bank Transfer','PAY-030',5),
(48,'2024-12-28',135800.00,'Cash','PAY-031',5),
(1,'2024-04-15',50000.00,'Cash','PAY-032',5),
(3,'2024-05-12',100000.00,'Bank Transfer','PAY-033',5),
(5,'2024-05-22',50000.00,'Cheque','PAY-034',5),
(8,'2024-06-05',150000.00,'Online','PAY-035',5),
(11,'2024-06-20',100000.00,'Bank Transfer','PAY-036',5),
(14,'2024-07-06',60000.00,'Cheque','PAY-037',5),
(17,'2024-07-22',100000.00,'Online','PAY-038',5),
(19,'2024-08-02',100000.00,'Bank Transfer','PAY-039',5),
(22,'2024-08-16',200000.00,'Bank Transfer','PAY-040',5),
(25,'2024-09-01',200000.00,'Cheque','PAY-041',5),
(28,'2024-09-18',90000.00,'Online','PAY-042',5),
(31,'2024-10-02',400000.00,'Bank Transfer','PAY-043',5),
(34,'2024-10-18',100000.00,'Cash','PAY-044',5),
(37,'2024-11-01',100000.00,'Cheque','PAY-045',5),
(40,'2024-11-18',100000.00,'Bank Transfer','PAY-046',5),
(43,'2024-12-01',150000.00,'Online','PAY-047',5),
(46,'2024-12-18',300000.00,'Bank Transfer','PAY-048',5),
(49,'2025-01-08',500000.00,'Bank Transfer','PAY-049',5),
(50,'2025-01-12',649000.00,'Bank Transfer','PAY-050',5);

INSERT INTO purchase_orders (po_number, vendor_id, po_date, expected_date, total_amount, status, approved_by,
created_by) VALUES
('PO-001',1,'2024-04-02','2024-04-12',50000.00,'Received',2,26),
('PO-002',2,'2024-04-08','2024-04-18',80000.00,'Received',2,26),
('PO-003',3,'2024-04-12','2024-04-22',120000.00,'Approved',2,26),
('PO-004',4,'2024-04-18','2024-04-28',65000.00,'Received',2,26),
('PO-005',5,'2024-04-22','2024-05-02',90000.00,'Received',2,26),
('PO-006',6,'2024-05-01','2024-05-11',45000.00,'Cancelled',2,26),
('PO-007',7,'2024-05-05','2024-05-15',200000.00,'Received',2,26),
('PO-008',8,'2024-05-10','2024-05-20',150000.00,'Received',2,26),
('PO-009',9,'2024-05-15','2024-05-25',30000.00,'Approved',2,26),
('PO-010',10,'2024-05-20','2024-05-30',75000.00,'Received',2,26),
('PO-011',11,'2024-05-25','2024-06-04',110000.00,'Received',2,26),
('PO-012',12,'2024-06-01','2024-06-11',400000.00,'Received',2,26),
('PO-013',13,'2024-06-05','2024-06-15',60000.00,'Approved',2,26),
('PO-014',14,'2024-06-10','2024-06-20',95000.00,'Received',2,26),
('PO-015',15,'2024-06-15','2024-06-25',500000.00,'Received',2,26),
('PO-016',16,'2024-06-20','2024-06-30',300000.00,'Received',2,26),
('PO-017',17,'2024-06-25','2024-07-05',140000.00,'Approved',2,26),
('PO-018',18,'2024-07-01','2024-07-11',380000.00,'Received',2,26),
('PO-019',19,'2024-07-05','2024-07-15',175000.00,'Received',2,26),
('PO-020',20,'2024-07-10','2024-07-20',145000.00,'Received',2,26),
('PO-021',21,'2024-07-15','2024-07-25',115000.00,'Approved',2,26),
('PO-022',22,'2024-07-20','2024-07-30',245000.00,'Received',2,26),
('PO-023',23,'2024-07-25','2024-08-04',88000.00,'Received',2,26),
('PO-024',24,'2024-08-01','2024-08-11',175000.00,'Received',2,26),
('PO-025',25,'2024-08-05','2024-08-15',290000.00,'Approved',2,26),
('PO-026',26,'2024-08-10','2024-08-20',48000.00,'Received',2,26),
('PO-027',27,'2024-08-15','2024-08-25',68000.00,'Received',2,26),
('PO-028',28,'2024-08-20','2024-08-30',88000.00,'Draft',2,26),
('PO-029',29,'2024-08-25','2024-09-04',340000.00,'Received',2,26),
('PO-030',30,'2024-09-01','2024-09-11',165000.00,'Received',2,26),
('PO-031',31,'2024-09-05','2024-09-15',580000.00,'Approved',2,26),
('PO-032',32,'2024-09-10','2024-09-20',480000.00,'Received',2,26),
('PO-033',33,'2024-09-15','2024-09-25',195000.00,'Received',2,26),
('PO-034',34,'2024-09-20','2024-09-30',98000.00,'Received',2,26),
('PO-035',35,'2024-09-25','2024-10-05',88000.00,'Approved',2,26),
('PO-036',36,'2024-10-01','2024-10-11',78000.00,'Received',2,26),
('PO-037',37,'2024-10-05','2024-10-15',125000.00,'Received',2,26),
('PO-038',38,'2024-10-10','2024-10-20',205000.00,'Received',2,26),
('PO-039',39,'2024-10-15','2024-10-25',165000.00,'Approved',2,26),
('PO-040',40,'2024-10-20','2024-10-30',135000.00,'Received',2,26),
('PO-041',41,'2024-10-25','2024-11-04',440000.00,'Received',2,26),
('PO-042',42,'2024-10-30','2024-11-09',340000.00,'Received',2,26),
('PO-043',43,'2024-11-05','2024-11-15',235000.00,'Approved',2,26),
('PO-044',44,'2024-11-10','2024-11-20',122000.00,'Received',2,26),
('PO-045',45,'2024-11-15','2024-11-25',320000.00,'Received',2,26),
('PO-046',46,'2024-11-20','2024-11-30',410000.00,'Approved',2,26),
('PO-047',47,'2024-11-25','2024-12-05',630000.00,'Received',2,26),
('PO-048',48,'2024-12-01','2024-12-11',112000.00,'Received',2,26),
('PO-049',49,'2024-12-10','2024-12-20',680000.00,'Draft',2,26),
('PO-050',50,'2024-12-15','2024-12-25',530000.00,'Approved',2,26);

INSERT INTO expenses (expense_date, account_id, dept_id, amount, description, receipt_ref, approved_by, created_by)
VALUES
('2024-04-05',37,1,15000.00,'Office rent April','REC-001',2,7),
('2024-04-10',38,3,5500.00,'Electricity bill April','REC-002',2,7),
('2024-04-15',40,1,12000.00,'Annual insurance premium','REC-003',2,7),
('2024-04-20',41,5,8000.00,'Digital advertising April','REC-004',2,7),
('2024-04-25',42,6,6500.00,'Staff travel April','REC-005',2,7),
('2024-05-05',37,1,15000.00,'Office rent May','REC-006',2,7),
('2024-05-10',38,3,5200.00,'Electricity bill May','REC-007',2,7),
('2024-05-12',43,14,3500.00,'Equipment repair May','REC-008',2,7),
('2024-05-15',44,3,1800.00,'Bank charges May','REC-009',2,7),
('2024-05-20',42,4,7200.00,'Sales team travel May','REC-010',2,7),
('2024-06-05',37,1,15000.00,'Office rent June','REC-011',2,7),
('2024-06-08',38,3,5800.00,'Electricity June','REC-012',2,7),
('2024-06-12',41,5,9500.00,'Marketing June','REC-013',2,7),
('2024-06-18',42,6,4200.00,'Travel June','REC-014',2,7),
('2024-06-22',43,14,2800.00,'Maintenance June','REC-015',2,7),
('2024-07-05',37,1,15000.00,'Rent July','REC-016',2,7),
('2024-07-08',38,3,5400.00,'Electricity July','REC-017',2,7),
('2024-07-12',40,1,6000.00,'Vehicle insurance July','REC-018',2,7),
('2024-07-18',41,5,11000.00,'Advertising July','REC-019',2,7),
('2024-07-25',44,3,2200.00,'Bank charges July','REC-020',2,7),
('2024-08-05',37,1,15000.00,'Rent August','REC-021',2,7),
('2024-08-08',38,3,6100.00,'Electricity August','REC-022',2,7),
('2024-08-12',43,14,4500.00,'Maintenance August','REC-023',2,7),
('2024-08-20',42,4,8800.00,'Travel August','REC-024',2,7),
('2024-08-28',41,5,10500.00,'Marketing August','REC-025',2,7),
('2024-09-05',37,1,15000.00,'Rent September','REC-026',2,7),
('2024-09-08',38,3,5600.00,'Electricity September','REC-027',2,7),
('2024-09-15',40,1,12000.00,'Insurance September','REC-028',2,7),
('2024-09-20',44,3,1900.00,'Bank charges September','REC-029',2,7),
('2024-09-25',42,6,5500.00,'Travel September','REC-030',2,7),
('2024-10-05',37,1,15000.00,'Rent October','REC-031',2,7),
('2024-10-08',38,3,5300.00,'Electricity October','REC-032',2,7),
('2024-10-12',41,5,12000.00,'Advertising October','REC-033',2,7),
('2024-10-18',43,14,3200.00,'Maintenance October','REC-034',2,7),
('2024-10-25',42,4,9200.00,'Travel October','REC-035',2,7),
('2024-11-05',37,1,15000.00,'Rent November','REC-036',2,7),
('2024-11-08',38,3,6200.00,'Electricity November','REC-037',2,7),
('2024-11-12',40,1,6500.00,'Insurance November','REC-038',2,7),
('2024-11-18',44,3,2100.00,'Bank charges November','REC-039',2,7),
('2024-11-25',41,5,13500.00,'Year-end marketing','REC-040',2,7),
('2024-12-05',37,1,15000.00,'Rent December','REC-041',2,7),
('2024-12-08',38,3,7000.00,'Electricity December','REC-042',2,7),
('2024-12-12',43,14,5500.00,'Year-end maintenance','REC-043',2,7),
('2024-12-15',42,6,6800.00,'Travel December','REC-044',2,7),
('2024-12-18',44,3,2500.00,'Bank charges December','REC-045',2,7),
('2024-12-20',50,1,8000.00,'Miscellaneous December','REC-046',2,7),
('2024-03-05',37,1,15000.00,'Rent March 2024','REC-047',2,7),
('2024-03-10',38,3,5100.00,'Electricity March 2024','REC-048',2,7),
('2024-03-15',42,4,7500.00,'Travel March 2024','REC-049',2,7),
('2024-03-25',41,5,9800.00,'Marketing March 2024','REC-050',2,7);

INSERT INTO bank_accounts (account_no, bank_name, branch, account_type, currency, balance, gl_account_id) VALUES
('001234567890','State Bank of India','Main Branch','Current','INR',5000000.00,3),
('001234567891','HDFC Bank','Connaught Place','Current','INR',3000000.00,3),
('001234567892','ICICI Bank','MG Road','Current','INR',2000000.00,3),
('001234567893','Axis Bank','Koramangala','Savings','INR',1500000.00,4),
('001234567894','Kotak Mahindra','Bandra','Current','INR',800000.00,3),
('001234567895','Punjab National Bank','Chandni Chowk','Savings','INR',600000.00,4),
('001234567896','Bank of Baroda','Andheri','Current','INR',400000.00,3),
('001234567897','Canara Bank','Jayanagar','Savings','INR',350000.00,4),
('001234567898','Union Bank','T Nagar','Current','INR',700000.00,3),
('001234567899','IndusInd Bank','Whitefield','Current','INR',900000.00,3),
('001234567900','Yes Bank','Banjara Hills','Current','INR',250000.00,3),
('001234567901','Citibank','Nariman Point','Current','USD',150000.00,3),
('001234567902','HSBC Bank','Fort','Current','USD',200000.00,3),
('001234567903','Deutsche Bank','BKC','Current','EUR',100000.00,3),
('001234567904','Standard Chartered','Worli','Current','GBP',80000.00,3),
('001234567905','DBS Bank','Powai','Savings','SGD',50000.00,4),
('001234567906','SBI Fixed Deposit','Main Branch','Fixed Deposit','INR',5000000.00,4),
('001234567907','HDFC Fixed Deposit','Connaught Place','Fixed Deposit','INR',2000000.00,4),
('001234567908','ICICI Fixed Deposit','MG Road','Fixed Deposit','INR',1000000.00,4),
('001234567909','Axis Fixed Deposit','Koramangala','Fixed Deposit','INR',500000.00,4),
('001234567910','SBI Overdraft','Main Branch','Overdraft','INR',-200000.00,3),
('001234567911','HDFC Overdraft','Connaught Place','Overdraft','INR',-100000.00,3),
('001234567912','Federal Bank','Kochi','Current','INR',300000.00,3),
('001234567913','South Indian Bank','Thrissur','Savings','INR',150000.00,4),
('001234567914','Karnataka Bank','Mangalore','Current','INR',200000.00,3),
('001234567915','DCB Bank','Pune','Current','INR',180000.00,3),
('001234567916','RBL Bank','Mumbai','Current','INR',220000.00,3),
('001234567917','Bandhan Bank','Kolkata','Savings','INR',120000.00,4),
('001234567918','IDFC First Bank','Chennai','Current','INR',280000.00,3),
('001234567919','AU Small Finance Bank','Jaipur','Savings','INR',90000.00,4),
('001234567920','Ujjivan Bank','Bangalore','Current','INR',160000.00,3),
('001234567921','Suryoday Bank','Nashik','Savings','INR',75000.00,4),
('001234567922','Equitas Bank','Hyderabad','Current','INR',195000.00,3),
('001234567923','Jana Bank','Ahmedabad','Savings','INR',110000.00,4),
('001234567924','ESAF Bank','Thrissur','Current','INR',85000.00,3),
('001234567925','Fincare Bank','Vadodara','Savings','INR',65000.00,4),
('001234567926','Paytm Payments Bank','Delhi','Current','INR',50000.00,3),
('001234567927','Airtel Payments Bank','Mumbai','Savings','INR',40000.00,4),
('001234567928','Fino Payments Bank','Mumbai','Current','INR',30000.00,3),
('001234567929','India Post Payments Bank','Delhi','Savings','INR',25000.00,4),
('001234567930','NSDL Payments Bank','Mumbai','Current','INR',35000.00,3),
('001234567931','JSFB','Jaipur','Fixed Deposit','INR',200000.00,4),
('001234567932','NKGSB Bank','Mumbai','Current','INR',140000.00,3),
('001234567933','Saraswat Bank','Mumbai','Savings','INR',175000.00,4),
('001234567934','Cosmos Bank','Pune','Current','INR',130000.00,3),
('001234567935','Abhyudaya Bank','Mumbai','Savings','INR',95000.00,4),
('001234567936','TJSB Bank','Thane','Current','INR',115000.00,3),
('001234567937','Apna Sahakari Bank','Mumbai','Savings','INR',80000.00,4),
('001234567938','Shamrao Vithal Bank','Mumbai','Current','INR',145000.00,3),
('001234567939','Bassein Catholic Bank','Vasai','Savings','INR',70000.00,4);

INSERT INTO bank_transactions (bank_account_id, txn_date, txn_type, amount, description, reference_no, balance_after)
VALUES
(1,'2024-04-01','Credit',500000.00,'Opening deposit','TXN-001',5000000.00),
(1,'2024-04-05','Credit',118000.00,'Invoice INV-001 receipt','TXN-002',5118000.00),
(1,'2024-04-10','Debit',50000.00,'PO-001 vendor payment','TXN-003',5068000.00),
(1,'2024-04-15','Debit',80000.00,'Salary payment April','TXN-004',4988000.00),
(1,'2024-04-20','Debit',15000.00,'Rent payment April','TXN-005',4973000.00),
(1,'2024-04-25','Credit',59000.00,'Invoice INV-002 receipt','TXN-006',5032000.00),
(2,'2024-05-01','Debit',5500.00,'Electricity bill','TXN-007',2994500.00),
(2,'2024-05-05','Credit',236000.00,'Invoice INV-004 receipt','TXN-008',3230500.00),
(2,'2024-05-10','Debit',10000.00,'Bank loan interest','TXN-009',3220500.00),
(1,'2024-05-15','Credit',47200.00,'Invoice INV-006 receipt','TXN-010',5079200.00),
(1,'2024-05-20','Credit',118000.00,'Invoice INV-007 receipt','TXN-011',5197200.00),
(2,'2024-05-25','Debit',12000.00,'Insurance premium','TXN-012',3208500.00),
(1,'2024-06-01','Debit',85000.00,'Salary June','TXN-013',5112200.00),
(1,'2024-06-05','Debit',5200.00,'Electricity June','TXN-014',5107000.00),
(2,'2024-06-10','Credit',212400.00,'Invoice INV-010 receipt','TXN-015',3420900.00),
(2,'2024-06-15','Debit',50000.00,'Advance to vendor','TXN-016',3370900.00),
(1,'2024-06-20','Credit',472000.00,'Invoice INV-012 receipt','TXN-017',5579000.00),
(1,'2024-06-25','Debit',40000.00,'Tax payment Q1','TXN-018',5539000.00),
(3,'2024-07-01','Credit',100000.00,'Transfer from SBI','TXN-019',2100000.00),
(3,'2024-07-05','Credit',94400.00,'Invoice INV-013 receipt','TXN-020',2194400.00),
(1,'2024-07-10','Credit',590000.00,'Invoice INV-015 receipt','TXN-021',6129000.00),
(1,'2024-07-15','Debit',88000.00,'Salary July','TXN-022',6041000.00),
(2,'2024-07-20','Credit',354000.00,'Invoice INV-016 receipt','TXN-023',3724900.00),
(2,'2024-07-25','Debit',200000.00,'Loan repayment','TXN-024',3524900.00),
(1,'2024-08-01','Debit',15000.00,'Rent August','TXN-025',6026000.00),
(3,'2024-08-05','Credit',177000.00,'Invoice INV-020 receipt','TXN-026',2371400.00),
(1,'2024-08-10','Credit',141600.00,'Invoice INV-021 receipt','TXN-027',6167600.00),
(2,'2024-08-15','Debit',6100.00,'Electricity August','TXN-028',3518800.00),
(1,'2024-08-20','Credit',106200.00,'Invoice INV-023 receipt','TXN-029',6273800.00),
(1,'2024-08-25','Debit',1500.00,'Bank charges August','TXN-030',6272300.00),
(2,'2024-09-01','Debit',88000.00,'Salary September','TXN-031',3430800.00),
(3,'2024-09-05','Credit',413000.00,'Invoice INV-029 receipt','TXN-032',2784400.00),
(1,'2024-09-10','Credit',59000.00,'Invoice INV-026 receipt','TXN-033',6331300.00),
(2,'2024-09-15','Debit',12000.00,'Insurance September','TXN-034',3418800.00),
(1,'2024-09-20','Credit',30000.00,'Insurance claim','TXN-035',6361300.00),
(1,'2024-09-25','Debit',50000.00,'Dividend payment','TXN-036',6311300.00),
(2,'2024-10-01','Debit',15000.00,'Rent October','TXN-037',3403800.00),
(2,'2024-10-05','Credit',590000.00,'Invoice INV-032 receipt','TXN-038',3993800.00),
(3,'2024-10-10','Credit',45000.00,'Customer receipt','TXN-039',2829400.00),
(1,'2024-10-15','Debit',88000.00,'Salary October','TXN-040',6223300.00),
(1,'2024-10-20','Credit',236000.00,'Invoice INV-033 receipt','TXN-041',6459300.00),
(2,'2024-10-25','Debit',75000.00,'Vendor payment Metro','TXN-042',3918800.00),
(2,'2024-11-01','Debit',45000.00,'Tax provision','TXN-043',3873800.00),
(3,'2024-11-05','Credit',248760.00,'Invoice INV-038 receipt','TXN-044',3078160.00),
(1,'2024-11-10','Debit',88000.00,'Salary November','TXN-045',6371300.00),
(2,'2024-11-15','Debit',6200.00,'Electricity November','TXN-046',3867600.00),
(1,'2024-11-20','Credit',531000.00,'Invoice INV-041 receipt','TXN-047',6902300.00),
(2,'2024-12-01','Debit',15000.00,'Rent December','TXN-048',3852600.00),
(1,'2024-12-10','Credit',767500.00,'Invoice INV-047 receipt','TXN-049',7669800.00),
(3,'2024-12-31','Credit',649000.00,'Invoice INV-050 receipt','TXN-050',3727160.00);

INSERT INTO assets (asset_code, asset_name, account_id, dept_id, purchase_date, purchase_cost, salvage_value,
useful_life_years, depreciation_rate, current_value) VALUES
('AST-001','Main Office Building',12,13,'2010-01-01',10000000.00,1000000.00,30,3.33,6667000.00),
('AST-002','Warehouse Building',12,12,'2012-06-01',5000000.00,500000.00,30,3.33,3833000.00),
('AST-003','Manufacturing Plant',13,6,'2015-03-01',8000000.00,800000.00,25,4.00,5600000.00),
('AST-004','Delivery Van 1',14,12,'2020-04-01',800000.00,80000.00,8,12.50,500000.00),
('AST-005','Delivery Van 2',14,12,'2020-05-01',800000.00,80000.00,8,12.50,500000.00),
('AST-006','Company Car 1',14,1,'2021-01-01',1200000.00,120000.00,6,16.67,840000.00),
('AST-007','Company Car 2',14,2,'2021-06-01',1000000.00,100000.00,6,16.67,717000.00),
('AST-008','CNC Machine 1',13,6,'2018-07-01',3000000.00,300000.00,15,6.67,1800000.00),
('AST-009','CNC Machine 2',13,6,'2018-08-01',3000000.00,300000.00,15,6.67,1800000.00),
('AST-010','Assembly Line',13,6,'2019-01-01',5000000.00,500000.00,20,5.00,3750000.00),
('AST-011','Server Rack 1',16,3,'2022-04-01',500000.00,50000.00,5,20.00,360000.00),
('AST-012','Server Rack 2',16,3,'2022-05-01',500000.00,50000.00,5,20.00,360000.00),
('AST-013','ERP Software',18,3,'2020-01-01',2000000.00,0.00,10,10.00,1200000.00),
('AST-014','Office Furniture Set 1',15,1,'2019-04-01',200000.00,20000.00,10,10.00,128000.00),
('AST-015','Office Furniture Set 2',15,2,'2019-05-01',150000.00,15000.00,10,10.00,96000.00),
('AST-016','Reception Furniture',15,13,'2020-01-01',80000.00,8000.00,10,10.00,57600.00),
('AST-017','Laptop Batch 1 (20 nos)',16,3,'2021-06-01',600000.00,60000.00,4,25.00,337500.00),
('AST-018','Laptop Batch 2 (15 nos)',16,1,'2022-04-01',450000.00,45000.00,4,25.00,303750.00),
('AST-019','Printer Set 1',16,13,'2021-01-01',50000.00,5000.00,5,20.00,27000.00),
('AST-020','Printer Set 2',16,1,'2022-01-01',60000.00,6000.00,5,20.00,43200.00),
('AST-021','CCTV System',16,26,'2021-04-01',120000.00,12000.00,8,12.50,85500.00),
('AST-022','AC Units (10 nos)',15,1,'2020-07-01',250000.00,25000.00,10,10.00,168750.00),
('AST-023','Generator',13,6,'2018-01-01',1500000.00,150000.00,15,6.67,967500.00),
('AST-024','Solar Panels',12,6,'2021-04-01',2000000.00,200000.00,20,5.00,1575000.00),
('AST-025','Forklift 1',13,12,'2019-06-01',800000.00,80000.00,10,10.00,480000.00),
('AST-026','Forklift 2',13,12,'2020-01-01',850000.00,85000.00,10,10.00,552500.00),
('AST-027','Packaging Machine',13,6,'2022-01-01',600000.00,60000.00,10,10.00,486000.00),
('AST-028','Quality Testing Equipment',13,14,'2021-01-01',400000.00,40000.00,10,10.00,288000.00),
('AST-029','Lab Equipment Set',13,11,'2020-07-01',1000000.00,100000.00,10,10.00,675000.00),
('AST-030','Fire Safety Equipment',16,26,'2022-01-01',150000.00,15000.00,10,10.00,121500.00),
('AST-031','Office Land',11,13,'2005-01-01',3000000.00,3000000.00,0,0.00,3000000.00),
('AST-032','Warehouse Land',11,12,'2008-01-01',2000000.00,2000000.00,0,0.00,2000000.00),
('AST-033','IP - Product Patent',18,11,'2018-06-01',500000.00,0.00,10,10.00,300000.00),
('AST-034','IP - Software License',18,3,'2020-01-01',300000.00,0.00,5,20.00,180000.00),
('AST-035','Trademark',18,5,'2015-01-01',100000.00,0.00,20,5.00,55000.00),
('AST-036','Truck 1',14,12,'2019-01-01',2000000.00,200000.00,8,12.50,1250000.00),
('AST-037','Truck 2',14,12,'2020-06-01',2200000.00,220000.00,8,12.50,1402500.00),
('AST-038','Weighbridge',13,12,'2018-04-01',500000.00,50000.00,20,5.00,325000.00),
('AST-039','Diesel Pump Set',13,6,'2019-07-01',200000.00,20000.00,10,10.00,126000.00),
('AST-040','Water Treatment Plant',12,6,'2017-01-01',1000000.00,100000.00,20,5.00,635000.00),
('AST-041','UPS System',16,3,'2021-04-01',200000.00,20000.00,5,20.00,128000.00),
('AST-042','Network Switches',16,3,'2022-01-01',100000.00,10000.00,5,20.00,81000.00),
('AST-043','WiFi Infrastructure',16,3,'2022-04-01',80000.00,8000.00,5,20.00,64800.00),
('AST-044','Biometric System',16,26,'2021-07-01',60000.00,6000.00,5,20.00,40500.00),
('AST-045','Conference Room AV',16,13,'2022-01-01',300000.00,30000.00,5,20.00,243000.00),
('AST-046','Reception Desk System',15,13,'2022-04-01',50000.00,5000.00,5,20.00,40500.00),
('AST-047','Electric Vehicles (2)',14,6,'2023-01-01',2400000.00,240000.00,8,12.50,2137500.00),
('AST-048','Drone Fleet',16,12,'2023-04-01',500000.00,50000.00,5,20.00,475000.00),
('AST-049','3D Printer',16,11,'2023-07-01',400000.00,40000.00,5,20.00,394000.00),
('AST-050','Robotic Arm',13,6,'2023-01-01',3000000.00,300000.00,10,10.00,2835000.00);

INSERT INTO tax_codes (tax_code, tax_name, tax_rate, tax_type) VALUES
('GST-0','GST Exempt',0.00,'GST'),('GST-5','GST 5%',5.00,'GST'),
('GST-12','GST 12%',12.00,'GST'),('GST-18','GST 18%',18.00,'GST'),
('GST-28','GST 28%',28.00,'GST'),('IGST-5','IGST 5%',5.00,'GST'),
('IGST-12','IGST 12%',12.00,'GST'),('IGST-18','IGST 18%',18.00,'GST'),
('IGST-28','IGST 28%',28.00,'GST'),('CGST-2.5','CGST 2.5%',2.50,'GST'),
('SGST-2.5','SGST 2.5%',2.50,'GST'),('CGST-6','CGST 6%',6.00,'GST'),
('SGST-6','SGST 6%',6.00,'GST'),('CGST-9','CGST 9%',9.00,'GST'),
('SGST-9','SGST 9%',9.00,'GST'),('CGST-14','CGST 14%',14.00,'GST'),
('SGST-14','SGST 14%',14.00,'GST'),('TDS-1','TDS 1% (Contractor)',1.00,'TDS'),
('TDS-2','TDS 2% (Professional)',2.00,'TDS'),('TDS-5','TDS 5% (Commission)',5.00,'TDS'),
('TDS-10','TDS 10% (Rent)',10.00,'TDS'),('TDS-30','TDS 30% (Non-Resident)',30.00,'TDS'),
('TCS-1','TCS 1% (Scrap)',1.00,'TCS'),('TCS-2','TCS 2% (Timber)',2.00,'TCS'),
('TCS-5','TCS 5% (Minerals)',5.00,'TCS'),('IT-10','Income Tax 10%',10.00,'Income Tax'),
('IT-20','Income Tax 20%',20.00,'Income Tax'),('IT-30','Income Tax 30%',30.00,'Income Tax'),
('IT-25','Income Tax 25% (Corp)',25.00,'Income Tax'),('IT-22','MAT 22%',22.00,'Income Tax'),
('CD-5','Custom Duty 5%',5.00,'Custom Duty'),('CD-10','Custom Duty 10%',10.00,'Custom Duty'),
('CD-15','Custom Duty 15%',15.00,'Custom Duty'),('CD-20','Custom Duty 20%',20.00,'Custom Duty'),
('CD-25','Custom Duty 25%',25.00,'Custom Duty'),('VAT-4','VAT 4%',4.00,'VAT'),
('VAT-5','VAT 5%',5.00,'VAT'),('VAT-12.5','VAT 12.5%',12.50,'VAT'),
('VAT-14.5','VAT 14.5%',14.50,'VAT'),('VAT-20','VAT 20%',20.00,'VAT'),
('CESS-1','Cess 1%',1.00,'Other'),('CESS-2','Cess 2%',2.00,'Other'),
('CESS-4','Cess 4% (Health)',4.00,'Other'),('SB-CESS','SB Cess 0.5%',0.50,'Other'),
('KK-CESS','KK Cess 0.5%',0.50,'Other'),('GST-0.25','GST 0.25% (Rough Diamond)',0.25,'GST'),
('GST-1.5','GST 1.5%',1.50,'GST'),('GST-3','GST 3% (Gold)',3.00,'GST'),
('IGST-0.25','IGST 0.25%',0.25,'GST'),('IGST-3','IGST 3% (Precious)',3.00,'GST');

INSERT INTO audit_logs (user_id, action, table_name, record_id, old_value, new_value, ip_address) VALUES
(1,'INSERT','users',50,'NULL','admin02 created','192.168.1.1'),
(1,'UPDATE','roles',1,'Admin','System Admin','192.168.1.1'),
(3,'INSERT','journal_entries',1,'NULL','Opening entry created','192.168.1.10'),
(5,'INSERT','payments',1,'NULL','Payment PAY-001 created','192.168.1.11'),
(12,'INSERT','invoices',1,'NULL','INV-001 created','192.168.1.12'),
(2,'UPDATE','users',5,'is_active=0','is_active=1','192.168.1.2'),
(1,'DELETE','audit_logs',NULL,'test record','NULL','192.168.1.1'),
(3,'UPDATE','journal_entries',5,'description','Rent payment April updated','192.168.1.10'),
(26,'INSERT','purchase_orders',1,'NULL','PO-001 created','192.168.1.20'),
(2,'APPROVE','purchase_orders',1,'Draft','Approved','192.168.1.2'),
(14,'INSERT','assets',1,'NULL','AST-001 registered','192.168.1.14'),
(23,'UPDATE','tax_codes',4,'rate=18','rate=18 confirmed','192.168.1.23'),
(7,'INSERT','expenses',1,'NULL','Expense REC-001 created','192.168.1.7'),
(2,'APPROVE','expenses',1,'Draft','Approved','192.168.1.2'),
(4,'VIEW','journal_entries',NULL,'NULL','Audit trail viewed','192.168.1.4'),
(1,'UPDATE','departments',1,'Head Office','HQ','192.168.1.1'),
(3,'INSERT','journal_entry_lines',1,'NULL','JEL created','192.168.1.10'),
(15,'UPDATE','bank_accounts',1,'balance','Balance updated','192.168.1.15'),
(5,'INSERT','bank_transactions',1,'NULL','TXN-001 created','192.168.1.11'),
(12,'UPDATE','invoices',3,'Draft','Issued','192.168.1.12'),
(3,'INSERT','journal_entries',10,'NULL','Depreciation entry','192.168.1.10'),
(26,'UPDATE','purchase_orders',6,'Approved','Cancelled','192.168.1.20'),
(12,'UPDATE','invoices',9,'Draft','Draft confirmed','192.168.1.12'),
(5,'INSERT','payments',32,'NULL','Partial payment INV-001','192.168.1.11'),
(7,'INSERT','expenses',25,'NULL','Marketing exp created','192.168.1.7'),
(2,'APPROVE','expenses',25,'NULL','Approved','192.168.1.2'),
(4,'VIEW','bank_transactions',NULL,'NULL','Bank recon reviewed','192.168.1.4'),
(1,'UPDATE','chart_of_accounts',1,'account_name','Cash updated','192.168.1.1'),
(14,'UPDATE','assets',4,'Active','Under Repair','192.168.1.14'),
(14,'UPDATE','assets',4,'Under Repair','Active','192.168.1.14'),
(23,'INSERT','tax_codes',50,'NULL','IGST-3 created','192.168.1.23'),
(3,'INSERT','journal_entries',50,'NULL','Closing entry created','192.168.1.10'),
(1,'APPROVE','journal_entries',50,'NULL','FY closed','192.168.1.1'),
(4,'VIEW','invoices',NULL,'NULL','AR aging reviewed','192.168.1.4'),
(15,'INSERT','bank_accounts',39,'NULL','New bank account added','192.168.1.15'),
(22,'INSERT','expenses',46,'NULL','Misc expense created','192.168.1.22'),
(2,'APPROVE','expenses',46,'NULL','Approved','192.168.1.2'),
(12,'INSERT','invoices',50,'NULL','INV-050 created','192.168.1.12'),
(5,'INSERT','payments',50,'NULL','PAY-050 created','192.168.1.11'),
(3,'UPDATE','journal_entries',49,'description','Closing prep updated','192.168.1.10'),
(1,'LOGIN','users',36,'NULL','CEO logged in','10.0.0.1'),
(1,'LOGIN','users',37,'NULL','CFO logged in','10.0.0.2'),
(26,'INSERT','vendors',50,'NULL','Vendor added','192.168.1.20'),
(12,'UPDATE','customers',50,'credit_limit=600000','credit_limit=650000','192.168.1.12'),
(2,'UPDATE','departments',50,'NULL','Vendor Mgmt updated','192.168.1.2'),
(4,'VIEW','assets',NULL,'NULL','Fixed asset register reviewed','192.168.1.4'),
(23,'UPDATE','tax_codes',1,'rate=0','GST-0 confirmed','192.168.1.23'),
(15,'INSERT','bank_transactions',50,'NULL','TXN-050 posted','192.168.1.15'),
(3,'INSERT','journal_entries',48,'NULL','Year-end accruals posted','192.168.1.10'),
(1,'LOGOUT','users',1,'NULL','Admin session ended','192.168.1.1');

INSERT INTO budgets (fy_id, dept_id, account_id, budget_amount, actual_amount, approved_by) VALUES
(25,1,36,1200000.00,1056000.00,37),(25,1,37,180000.00,180000.00,37),
(25,1,38,70000.00,65800.00,37),(25,1,40,150000.00,148000.00,37),
(25,1,41,100000.00,122000.00,37),(25,1,42,80000.00,75000.00,37),
(25,2,36,800000.00,750000.00,37),(25,2,38,30000.00,28000.00,37),
(25,3,36,600000.00,580000.00,37),(25,3,38,80000.00,75000.00,37),
(25,3,44,20000.00,18500.00,37),(25,4,36,700000.00,680000.00,37),
(25,4,41,300000.00,320000.00,37),(25,4,42,200000.00,195000.00,37),
(25,5,41,500000.00,520000.00,37),(25,5,42,100000.00,95000.00,37),
(25,6,36,900000.00,880000.00,37),(25,6,38,60000.00,58000.00,37),
(25,6,43,100000.00,95000.00,37),(25,7,36,400000.00,390000.00,37),
(25,8,36,350000.00,340000.00,37),(25,9,36,300000.00,290000.00,37),
(25,10,36,450000.00,440000.00,37),(25,11,36,500000.00,485000.00,37),
(25,12,36,600000.00,590000.00,37),(25,13,37,200000.00,195000.00,37),
(25,14,36,250000.00,240000.00,37),(25,15,36,200000.00,195000.00,37),
(25,16,36,300000.00,290000.00,37),(25,17,36,200000.00,195000.00,37),
(25,18,36,150000.00,145000.00,37),(25,19,36,180000.00,175000.00,37),
(25,20,36,200000.00,195000.00,37),(25,1,45,500000.00,480000.00,37),
(25,1,46,200000.00,195000.00,37),(25,1,47,50000.00,45000.00,37),
(25,1,39,200000.00,192000.00,37),(25,1,44,30000.00,28000.00,37),
(25,3,16,100000.00,95000.00,37),(25,6,35,5000000.00,4800000.00,37),
(25,1,31,20000000.00,18500000.00,37),(25,1,32,500000.00,480000.00,37),
(25,1,33,2000000.00,1950000.00,37),(25,1,34,8000000.00,7500000.00,37),
(25,4,36,700000.00,685000.00,37),(25,11,49,200000.00,195000.00,37),
(25,1,50,150000.00,148000.00,37),(25,6,43,80000.00,75000.00,37),
(25,5,41,600000.00,610000.00,37),(25,3,43,50000.00,48000.00,37);

SELECT * FROM users;

SELECT * FROM customers;

SELECT * FROM vendors;

SELECT * FROM departments;

SELECT * FROM account_categories;

SELECT * FROM users
WHERE is_active = 1;

SELECT * FROM customers
WHERE credit_limit > 200000;

SELECT * FROM invoices
WHERE status = 'Paid';

SELECT * FROM invoices
WHERE status = 'Issued';

SELECT * FROM purchase_orders
WHERE status = 'Approved';

SELECT COUNT(*) AS Total_Customers
FROM customers;

SELECT COUNT(*) AS Total_Vendors
FROM vendors;

SELECT COUNT(*) AS Total_Users
FROM users;

SELECT MAX(credit_limit) AS Highest_Credit
FROM customers;

SELECT MIN(credit_limit) AS Lowest_Credit
FROM customers;

SELECT AVG(credit_limit) AS Average_Credit
FROM customers;

SELECT SUM(total_amount) AS Total_Invoice_Amount
FROM invoices;

SELECT customer_name
FROM customers
ORDER BY customer_name ASC;

SELECT vendor_name
FROM vendors
ORDER BY vendor_name DESC;

SELECT * FROM customers
LIMIT 10;

SELECT u.username, r.role_name
FROM users u
JOIN roles r
ON u.role_id = r.role_id;

SELECT u.username, d.dept_name
FROM users u
JOIN departments d
ON u.dept_id = d.dept_id;

SELECT i.invoice_no, c.customer_name
FROM invoices i
JOIN customers c
ON i.customer_id = c.customer_id;


SELECT p.payment_id, i.invoice_no, p.amount
FROM payments p
JOIN invoices i
ON p.invoice_id = i.invoice_id;


SELECT p.po_number, v.vendor_name
FROM purchase_orders p
JOIN vendors v
ON p.vendor_id = v.vendor_id;


SELECT * FROM customers
WHERE customer_name LIKE 'A%';


SELECT * FROM vendors
WHERE vendor_name LIKE '%Tech%';


SELECT status, COUNT(*) AS Total
FROM invoices
GROUP BY status;


SELECT dept_id, COUNT(*) AS Total_Users
FROM users
GROUP BY dept_id;

SELECT customer_name, credit_limit
FROM customers
ORDER BY credit_limit DESC
LIMIT 10;