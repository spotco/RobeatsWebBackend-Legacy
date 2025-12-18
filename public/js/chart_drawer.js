var COLORS;
COLORS = {
    red: 'rgb(255, 99, 132)',
    orange: 'rgb(255, 159, 64)',
    yellow: 'rgb(255, 205, 86)',
    green: 'rgb(75, 192, 192)',
    blue: 'rgb(54, 162, 235)',
    purple: 'rgb(153, 102, 255)',
    grey: 'rgb(201, 203, 207)',
    __index: {},
    index: function(i) {
        if (COLORS.__index[i] == undefined) {
            COLORS.__index[i] = "rgb({0},{1},{2})"
                .replace("{0}",Math.floor(Math.random()*255))
                .replace("{1}",Math.floor(Math.random()*255))
                .replace("{2}",Math.floor(Math.random()*255))
        }
        return COLORS.__index[i]
    }
};

var _ctx = null;

var _line_dataset = [{
    label: "Dates",
    data: [],
    borderColor: COLORS.red,
    fill: false
}]

var _graph_data = {
    type: 'line',
    data: {
        labels: [],
        datasets: _line_dataset
    }
}

function bind_button(id, fn) {
    var obj = $("#" + id)
    obj.text(id)
    obj.click(function () {
        fn();
    })
}