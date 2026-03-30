<!DOCTYPE html>
<html>
<head>
  <title>Anaconda Pawn</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  
  <style>
    body {
      font-family: Arial;
      background: #0f0f0f;
      color: white;
      margin: 0;
      padding: 15px;
    }

    h1 {
      text-align: center;
      color: #4CAF50;
    }

    .search {
      width: 100%;
      padding: 10px;
      margin-bottom: 15px;
      border-radius: 8px;
      border: none;
    }

    .card {
      background: #1c1c1c;
      padding: 15px;
      margin-bottom: 12px;
      border-radius: 10px;
    }

    .name {
      color: #4CAF50;
      font-weight: bold;
    }

    .stars {
      color: gold;
    }

    button {
      background: red;
      border: none;
      padding: 5px 10px;
      color: white;
      border-radius: 6px;
      margin-top: 10px;
      cursor: pointer;
    }

    .form {
      background: #1c1c1c;
      padding: 15px;
      border-radius: 10px;
      margin-top: 20px;
    }

    input, textarea, select {
      width: 100%;
      margin-top: 8px;
      padding: 8px;
      border-radius: 6px;
      border: none;
    }

    .avg {
      text-align: center;
      margin-bottom: 15px;
      font-size: 18px;
    }
  </style>
</head>

<body>

<h1>🏪 Anaconda Pawn</h1>
<p style="text-align:center;">Trusted pawn shop with great prices and service.</p>

<div class="avg" id="average"></div>

<input class="search" id="search" placeholder="Search reviews...">

<div id="reviews"></div>

<div class="form">
  <h3>Add Review</h3>
  <input id="name" placeholder="Your name">
  <select id="rating">
    <option value="5">5 Stars</option>
    <option value="4">4 Stars</option>
    <option value="3">3 Stars</option>
    <option value="2">2 Stars</option>
    <option value="1">1 Star</option>
  </select>
  <textarea id="text" placeholder="Write your review..."></textarea>
  <button onclick="addReview()">Submit</button>
</div>

<script>
let reviews = JSON.parse(localStorage.getItem("reviews")) || [
  {name:"Jen H.", rating:5, text:"The owners are trustworthy and honest. They will get you the best price whether you're pawning or buying."},
  {name:"Brenda S.", rating:5, text:"Great service, experienced staff. Definitely will return."},
  {name:"Zach W.", rating:5, text:"Fair, courteous and educated in the field. Highly recommend this shop."}
];

function save() {
  localStorage.setItem("reviews", JSON.stringify(reviews));
}

function display() {
  let container = document.getElementById("reviews");
  let search = document.getElementById("search").value.toLowerCase();
  container.innerHTML = "";

  let total = 0;

  reviews.forEach((r, i) => {
    if (r.text.toLowerCase().includes(search) || r.name.toLowerCase().includes(search)) {
      total += r.rating;

      let stars = "⭐".repeat(r.rating);

      container.innerHTML += `
        <div class="card">
          <div class="name">${r.name}</div>
          <div class="stars">${stars}</div>
          <p>${r.text}</p>
          <button onclick="deleteReview(${i})">Delete</button>
        </div>
      `;
    }
  });

  let avg = reviews.length ? (reviews.reduce((a,b)=>a+b.rating,0)/reviews.length).toFixed(1) : 0;
  document.getElementById("average").innerText = "⭐ Average Rating: " + avg;
}

function addReview() {
  let name = document.getElementById("name").value;
  let rating = parseInt(document.getElementById("rating").value);
  let text = document.getElementById("text").value;

  if (!name || !text) {
    alert("Fill everything out!");
    return;
  }

  reviews.push({name, rating, text});
  save();
  display();

  document.getElementById("name").value = "";
  document.getElementById("text").value = "";
}

function deleteReview(i) {
  reviews.splice(i,1);
  save();
  display();
}

document.getElementById("search").addEventListener("input", display);

display();
</script>

</body>
</html>

