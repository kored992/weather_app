import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/assets/provider/weather_provider.dart';
import 'package:weather_app/style.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _emailcontroller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        actions: const [
          Custombutton(
            show: true,
            mytext: 'Units',
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          // SvgPicture.asset(
          //   'lib/assets/weather_logo.svg',
          //   height: 100,
          // ),
          const Text(
            'How\'s the\nsky looking\ntoday?',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white, fontSize: 50, fontWeight: FontWeight.bold),
          ),
          const SizedBox(
            height: 20,
          ),
          Container(
            padding: const EdgeInsets.all(7),
            decoration: ShapeDecoration(
              color: container_color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {});
                if (value.length > 2) {
                  weatherProvider.searchLocations(value);
                  print(weatherProvider.locations);
                  weatherProvider
                      .getWeatherForLocation(weatherProvider.locations[0]);

                  print('oooooyoooo');
                }
              },
              textAlignVertical: TextAlignVertical.center,
              cursorColor: const Color.fromARGB(255, 9, 26, 112),
              keyboardType: TextInputType.text,
              // autofillHints: const [AutofillHints.email],
              // onEditingComplete: () => TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              controller: _emailcontroller,
              style: const TextStyle(color: Color(0xFF94959D), fontSize: 15),
              decoration: const InputDecoration(
                  // labelText: 'email',
                  contentPadding: EdgeInsets.only(left: 10),
                  border: InputBorder.none,
                  prefixIcon: Icon(
                    Icons.search,
                    color: Color.fromARGB(255, 216, 216, 216),
                  ),
                  hintText: 'Search for a place',
                  hintStyle: TextStyle(
                    color: Color.fromARGB(255, 216, 216, 216),
                    fontSize: 16,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w500,
                    height: 1.50,
                  )),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Container(
            height: 63,
            decoration: BoxDecoration(
              // image: DecorationImage(image: ),
              color: primaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'Search',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
          Consumer(builder: (context, WeatherProvider provider, child) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            } else if (provider.error != null) {
              return Center(
                child: Text(
                  provider.error!,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            } else if (provider.locations.isEmpty) {
              return const Center(
                child: Text(
                  'No locations found.',
                  style: TextStyle(color: Colors.white),
                ),
              );
            } else {
              return SizedBox(
                child: ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    const SizedBox(
                      height: 40,
                    ),
                    Container(
                      height: 286,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          children: [
                            Text(
                              '${provider.locations[0].name}, ${provider.locations[0].country}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Consumer<WeatherProvider>(
                      builder: (context, value, child) {
                        if (value.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (value.error != null) {
                          return Center(
                            child: Text(
                              value.error!,
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        } else if (value.locations.isEmpty) {
                          return const SizedBox.shrink();
                        } else {
                          return GridView(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.2,
                            ),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              Container(
                                height: 100,
                                decoration: BoxDecoration(
                                  color: container_color,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Feels like',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 20),
                                      ),
                                      Text(
                                        '60',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 40),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 100,
                                decoration: BoxDecoration(
                                  color: container_color,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Humidity',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 20),
                                      ),
                                      Text(
                                        '46%',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 40),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 100,
                                decoration: BoxDecoration(
                                  color: container_color,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Wind',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 20),
                                      ),
                                      Text(
                                        '9 mph',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 40),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 100,
                                decoration: BoxDecoration(
                                  color: container_color,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Precipitation',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 20),
                                      ),
                                      Text(
                                        'O in',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 40),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const Text("Daily Forecast",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(
                      height: 20,
                    ),
                    GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: 7,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: container_color,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        }),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: container_color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Hourly forecast",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Custombutton(
                                  show: false,
                                  c: contain,
                                  mytext: "Tuesday",
                                )
                              ],
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: provider
                                  .currentWeather?.hourlyForecast.length,
                              itemBuilder: (context, index) {
                                var hour =
                                    provider.currentWeather?.hourlyForecast;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  height: 50,
                                  decoration: BoxDecoration(
                                      color: contain,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20.0, vertical: 8),
                                        child: Text(
                                          '${hour?.first}PM',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15),
                                        ),
                                      ),
                                      const Spacer(),
                                      const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text(
                                          '60°',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 15),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              );
            }
          })
        ],
      ),
    );
  }
}

class Custombutton extends StatelessWidget {
  const Custombutton(
      {super.key, required this.mytext, required this.show, this.c});
  final String mytext;
  final bool show;
  final Color? c;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c ?? container_color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Visibility(
              visible: show,
              child: const Icon(
                Icons.settings,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              mytext,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(
              width: 10,
            ),
          ],
        ),
      ),
    );
  }
}
