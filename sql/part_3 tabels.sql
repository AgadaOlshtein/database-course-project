CREATE TABLE CUSTOMERS(
Email Varchar (50) NOT NULL PRIMARY KEY,
NameFirst Varchar (20) NULL,
NameLast Varchar (20) NULL,
 CONSTRAINT pk_Email CHECK (Email LIKE ('%@%.%'))
)

CREATE TABLE SEARCHES(
    IPAddress VARCHAR(45) NOT NULL,
    SearchDT DATETIME NOT NULL,
    Category VARCHAR(100) NULL,
    DistributionAreas VARCHAR(100) NULL ,
    SearchContent TEXT NULL,
    PRIMARY KEY (IPAddress, SearchDT),

)
CREATE TABLE PRODUCTS(
    Barcode_SKU VARCHAR(10) NOT NULL PRIMARY KEY,
    Product_Name  VARCHAR(40)  NULL,
    URL_Picture VARCHAR(100) NULL,
    Category VARCHAR(100) NULL,
    Price MONEY NOT NULL,
    Details TEXT NULL,

CONSTRAINT pk_Price CHECK (Price>=0)
)

CREATE TABLE STORES(
    Email VARCHAR(50) NOT NULL,
    PhoneNumber VARCHAR(15) NULL ,
    StoreName VARCHAR(50) NOT NULL ,
    Address_Zip_Code VARCHAR(10)  NOT NULL,
    Address_City VARCHAR(15) NOT NULL,
    Address_Country VARCHAR(15) NOT NULL,
    PRIMARY KEY (Email),
CONSTRAINT pk_Email1 CHECK (Email LIKE '%@%.%'),
CONSTRAINT Ck_Zip_Code CHECK (Address_Zip_Code LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
)

CREATE TABLE RECIPIENTS(
    Phone_Number_Recipitent Varchar(15) NOT NULL,
Delivery_receipt_date Date NOT NULL ,
    NameFirst VARCHAR(10)  NULL,
    NameLast VARCHAR(15)  NULL,
    Address_Zip_Code VARCHAR(10) NOT NULL,
    Address_City VARCHAR(15) NOT NULL,
    Address_Country VARCHAR(15) NOT NULL,
PRIMARY KEY (Phone_Number_Recipitent, Delivery_receipt_date),
CONSTRAINT Ck1_Zip_Code CHECK (Address_Zip_Code LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
)

CREATE TABLE SENDER_CUSTOMERS(
Email Varchar (50) NOT NULL PRIMARY KEY,
PhoneNumber Varchar(15)  NULL,
CONSTRAINT fk_Customer
FOREIGN KEY (Email)
REFERENCES CUSTOMERS(Email),


)


CREATE TABLE REGISTERED_CUSTOMERS(
Email Varchar(50) NOT NULL PRIMARY KEY,
CustomerPassword Varchar (6)  NULL,
CONSTRAINT fk_Customer1
FOREIGN KEY (Email)
REFERENCES CUSTOMERS(Email),
CONSTRAINT Ck_CustomerPasswordLEN CHECK (LEN(CustomerPassword)=6),
 
)

CREATE TABLE CREDIT_CARDS(
CreditCardNumber Varchar (16) NOT NULL PRIMARY KEY,
NameOfOwner Varchar (15) NOT NULL,
Expire_Date VARCHAR(5) NOT NULL,
CVV Varchar (3) NOT NULL,

CONSTRAINT pk_CreditCardNumber CHECK  (LEN(CAST(CreditCardNumber AS VARCHAR)) = 16),
CONSTRAINT ck_CVV CHECK (CVV LIKE '[0-9][0-9][0-9]'),
CONSTRAINT ck_Expire_Date CHECK (Expire_Date LIKE '[0-9][0-9]/[0-9][0-9]'),

)


CREATE TABLE ORDERS(
  OrderNumber int NOT NULL PRIMARY KEY,
  DateOrder DATE NOT NULL,
  PhoneNumber Varchar(15) NOT NULL,
  DiscountCode Varchar(15)  NULL,
  ShippingDate DATE NOT NULL,
  OrderInstruction TEXT NULL,
  EmailStore Varchar(50) NOT NULL,
  EmailSender Varchar(50) NOT NULL,
  Phone_Number_Recipitent Varchar(15) NOT NULL,
  Delivery_receipt_date Date NOT NULL ,
  CreditCardNumber Varchar (16) NOT NULL

  CONSTRAINT fk_STORES
  FOREIGN KEY (EmailStore)
  REFERENCES  STORES(Email),
  CONSTRAINT fk_RECIPIENTS
  FOREIGN KEY (Phone_Number_Recipitent, Delivery_receipt_date)
  REFERENCES  RECIPIENTS(Phone_Number_Recipitent,Delivery_receipt_date),
  CONSTRAINT fk_SENDER
  FOREIGN KEY (EmailSender)
  REFERENCES  SENDER_CUSTOMERS(Email),
  CONSTRAINT fk_CreditCardNum
  FOREIGN KEY (CreditCardNumber)
  REFERENCES  CREDIT_CARDS(CreditCardNumber),
  

)

CREATE TABLE MADE_BY(
OrderNumber int NOT NULL,
Email VARCHAR(50) NOT NULL,

 PRIMARY KEY (OrderNumber, Email),
 CONSTRAINT fk2_STORES
 FOREIGN KEY (Email)
 REFERENCES  STORES(Email),
 CONSTRAINT fk2_ORDERS
 FOREIGN KEY (OrderNumber)
 REFERENCES ORDERS(OrderNumber)

)

CREATE TABLE REVIEWS(
Barcode_SKU VARCHAR(10) NOT NULL,
IPAdress VARCHAR(100) NOT NULL,
DT DATETIME NOT NULL,
NickName VARCHAR(20)  NULL,
ProductRank int not null,
Content TEXT NULL,
PRIMARY KEY (Barcode_SKU , IPAdress,DT),
CONSTRAINT fk_PRODUCTS1
FOREIGN KEY (Barcode_SKU)
REFERENCES  PRODUCTS(Barcode_SKU)
)

CREATE TABLE SEARCHES_OF(
IPAddress VARCHAR(45) NOT NULL,
SearchDT DATETIME NOT NULL,
Barcode_SKU VARCHAR(10) NOT NULL,
PRIMARY KEY (IPAddress, SearchDT,Barcode_SKU),

CONSTRAINT fk_SEARCHES
FOREIGN KEY (IPAddress,SearchDT)
REFERENCES  SEARCHES(IPAddress,SearchDT),
CONSTRAINT fk_PRODUCTS
FOREIGN KEY (Barcode_SKU)
REFERENCES PRODUCTS(Barcode_SKU),
)

CREATE TABLE ACCOMPANYING_TO(
Barcode_SKU_a VARCHAR(10) NOT NULL,
Barcode_SKU_b VARCHAR(10) NOT NULL,
PRIMARY KEY (Barcode_SKU_a,Barcode_SKU_b),
CONSTRAINT fk_PRODUCTS2
FOREIGN KEY (Barcode_SKU_a)
REFERENCES PRODUCTS(Barcode_SKU),
CONSTRAINT fk_PRODUCTS4
FOREIGN KEY (Barcode_SKU_b)
REFERENCES PRODUCTS(Barcode_SKU)
)

CREATE TABLE INCLUDES(
OrderNumber INT NOT NULL,
Barcode_SKU VARCHAR(10) NOT NULL,
Amount INT NOT NULL,
PRIMARY KEY (OrderNumber,Barcode_SKU),
CONSTRAINT fk_PRODUCTS3
FOREIGN KEY (Barcode_SKU)
REFERENCES PRODUCTS(Barcode_SKU),
CONSTRAINT  fk_ORDERES
FOREIGN KEY (OrderNumber)
REFERENCES ORDERS(OrderNumber)
)

CREATE TABLE CATEGORIES(
Category varchar(100) NOT NULL PRIMARY KEY
)
INSERT INTO CATEGORIES VALUES
('Thank you'), ('baby birth'), ('mothers day'), ('Im sorry'), ('autumn'), ('winter'), ('summer'), ('fathers day'),
('spring'), ('easter'), ('love& romance'), ('birthday'), ('marriage'), ('womens day'), ('chrismas'), ('best seller'),
('get well'), ('valentines day'), ('thanksgiving')

ALTER TABLE SEARCHES
ADD CONSTRAINT FK_CATEGORIE
FOREIGN KEY(Category)
REFERENCES CATEGORIES (Category)

ALTER TABLE PRODUCTS
ADD CONSTRAINT FK_CATEGORIE2
FOREIGN KEY(Category)
REFERENCES CATEGORIES (Category)

CREATE TABLE DISCOUNTCODE(
DiscountCode varchar(15) NOT NULL,
PRIMARY KEY (DiscountCode)
)

INSERT INTO DISCOUNTCODE VALUES
('10%OFF'), ('15%OFF'), ('20%OFF'), ('BIG_80%OFF')

ALTER TABLE ORDERS
ADD CONSTRAINT FK_DiscountCode
FOREIGN KEY(DiscountCode)
REFERENCES DISCOUNTCODE (DiscountCode)
