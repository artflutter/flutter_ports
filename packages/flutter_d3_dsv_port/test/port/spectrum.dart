// Original code, not ported from d3-dsv: test support.
// Embedded csv-spectrum 1.0.0 fixtures (BSD-2-Clause, Max Ogden).
// npm archive SHA-1: 591ac9ff48ad4f3eb4338457bc9801b349e3d628.
const spectrumSamples = <(String, List<Map<String, String>>)>[
  (
    'a,b,c\n1,2,3\n"Once upon \na time",5,6\n7,8,9\n',
    [
      {'a': '1', 'b': '2', 'c': '3'},
      {'a': 'Once upon \na time', 'b': '5', 'c': '6'},
      {'a': '7', 'b': '8', 'c': '9'},
    ],
  ),
  (
    'first,last,address,city,zip\nJohn,Doe,120 any st.,"Anytown, WW",08123',
    [
      {
        'first': 'John',
        'last': 'Doe',
        'address': '120 any st.',
        'city': 'Anytown, WW',
        'zip': '08123',
      },
    ],
  ),
  (
    'a,b,c\r\n1,"",""\r\n2,3,4',
    [
      {'a': '1', 'b': '', 'c': ''},
      {'a': '2', 'b': '3', 'c': '4'},
    ],
  ),
  (
    'a,b\n1,"ha ""ha"" ha"\n3,4\n',
    [
      {'a': '1', 'b': 'ha "ha" ha'},
      {'a': '3', 'b': '4'},
    ],
  ),
  (
    'key,val\n1,"{""type"": ""Point"", ""coordinates"": [102.0, 0.5]}"\n',
    [
      {'key': '1', 'val': '{"type": "Point", "coordinates": [102.0, 0.5]}'},
    ],
  ),
  (
    'a,b,c\n1,"",""\n2,3,4',
    [
      {'a': '1', 'b': '', 'c': ''},
      {'a': '2', 'b': '3', 'c': '4'},
    ],
  ),
  (
    'a,b,c\r\n1,2,3\r\n"Once upon \r\na time",5,6\r\n7,8,9\r\n',
    [
      {'a': '1', 'b': '2', 'c': '3'},
      {'a': 'Once upon \r\na time', 'b': '5', 'c': '6'},
      {'a': '7', 'b': '8', 'c': '9'},
    ],
  ),
  (
    'a,b\n1,"ha \n""ha"" \nha"\n3,4\n',
    [
      {'a': '1', 'b': 'ha \n"ha" \nha'},
      {'a': '3', 'b': '4'},
    ],
  ),
  (
    'a,b,c\n1,2,3\n',
    [
      {'a': '1', 'b': '2', 'c': '3'},
    ],
  ),
  (
    'a,b,c\r\n1,2,3\r\n',
    [
      {'a': '1', 'b': '2', 'c': '3'},
    ],
  ),
  (
    'a,b,c\n1,2,3\n4,5,ʤ',
    [
      {'a': '1', 'b': '2', 'c': '3'},
      {'a': '4', 'b': '5', 'c': 'ʤ'},
    ],
  ),
];
