const mysql = require('mysql2');
const db = mysql.createConnection({
host:'localhost',
user:'root',
password:'password',
database:'commute_db'});
db.connect((err)=>{
if(err){
console.log("DataBase connection lost");
return;}
console.log("Connection success of sql");
});
module.exports = db;