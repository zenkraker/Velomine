# Demo rides

Real rides for the demo's five members, one anonymous athlete each, from the
[GoldenCheetah OpenData](https://osf.io/6hfpz/) project. The data is published under
[CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/): no attribution is required, and we give it anyway, with
thanks to the athletes who shared their rides.

Each file is one ride as OpenData publishes it, gzipped and otherwise unchanged: `secs,km,power,hr,cad,alt`, a row a
second. The name is the member (the order they joined the demo club in) and the local start time of the original file.
OpenData has no positions, so `DemoRides.cs` draws the route; it also drops the sensors a member does not have, and
moves the rides to the last three months.

| Member | Athlete | Rides from | to |
|--------|---------|------------|----|
| 1 Giulia Rossi | `fead7df2-7bc1-4682-bd0f-c4c77c654771` | 2016-03-10 | 2016-06-07 |
| 2 Marco Bianchi | `320bc6cd-31e4-4b0b-9b34-033f5011ecb0` | 2016-10-30 | 2017-01-27 |
| 3 Luca Ferri | `edecc019-0b7c-4f54-ad81-488efdd15730` | 2017-02-23 | 2017-05-23 |
| 4 Sara Conti | `6d03803e-c4b1-49d9-89ac-a0732ee0018d` | 2015-07-04 | 2015-10-01 |
| 5 Davide Serra | `ae4b2ab7-5be2-4324-9018-62d6810f2c0f` | 2014-01-11 | 2014-04-10 |

Of the activities of those 90 days, these were left out:

- rides shorter than 20 minutes;
- outdoor ones slower than 12 km/h on average (walks);
- a second recording of a ride already kept (a second device, or the same file with another time zone);
- for member 5, who has no sensors, indoor rides.

Of the rest, each member keeps 12: the last eight (enough recent riding for the training goal the demo rider's week is
built with), the ones that hold the best 2, 5, 10 and 20 minutes (so the critical-power fit and the FTP are those of
the whole window), and the others spread evenly over the 90 days.

Member 3's window ends on a ride two days after the one before it, with none between: the demo training week is built
on that.

The demo profiles take each athlete's weight, and for members 1 to 3 an FTP of 95 % of their best 20 minutes here.
